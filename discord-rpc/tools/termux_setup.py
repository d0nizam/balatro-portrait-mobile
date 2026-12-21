#!/usr/bin/env python3
"""Prepare a native ARM64 Termux toolchain for Balatro Discord RPC.

This uses Termux packages for host tools, a community-built AArch64-hosted
Android NDK r25c release, and the official Google Android SDK platform archive
(android.jar only). The Discord Social SDK AAR remains a user-provided file.
"""
from __future__ import annotations

import argparse
import hashlib
import json
import os
import platform
import re
import shutil
import subprocess
import sys
import tarfile
import tempfile
import time
import urllib.error
import urllib.request
import zipfile
from dataclasses import dataclass
from pathlib import Path, PurePosixPath
from typing import Any
import xml.etree.ElementTree as ET

NDK_REPO = "zryyoung/openjdk-Termux"
NDK_TAG = "android-ndk-r25c"
NDK_REVISION = "25.2.9519653"
NDK_API_URL = f"https://api.github.com/repos/{NDK_REPO}/releases/tags/{NDK_TAG}"
ANDROID_REPOSITORY_URL = "https://dl.google.com/android/repository/repository2-1.xml"
USER_AGENT = "BalatroDiscordRPC-TermuxBuilder/0.4"
TERMUX_PACKAGES = (
    "python", "git", "cmake", "ninja", "clang", "make",
    "aapt", "aapt2", "d8", "apksigner", "zip", "unzip", "curl",
    "wget", "tar", "xz-utils", "binutils",
)


class SetupError(RuntimeError):
    pass


@dataclass(frozen=True)
class TermuxEnvironment:
    android_home: Path
    ndk_root: Path
    android_jar: Path
    d8: Path
    cmake: str
    ninja: str


def http_json(url: str) -> dict[str, Any]:
    request = urllib.request.Request(
        url,
        headers={"User-Agent": USER_AGENT, "Accept": "application/vnd.github+json"},
    )
    try:
        with urllib.request.urlopen(request, timeout=60) as response:
            data = json.loads(response.read().decode("utf-8"))
    except (OSError, urllib.error.URLError, json.JSONDecodeError) as exc:
        raise SetupError(f"Неуспешна заявка към {url}: {exc}") from exc
    if not isinstance(data, dict):
        raise SetupError(f"Неочакван отговор от {url}.")
    return data


def download_file(url: str, destination: Path, expected_sha256: str | None = None) -> str:
    destination.parent.mkdir(parents=True, exist_ok=True)
    request = urllib.request.Request(url, headers={"User-Agent": USER_AGENT})
    digest = hashlib.sha256()
    temporary = destination.with_suffix(destination.suffix + ".part")
    total = 0
    try:
        with urllib.request.urlopen(request, timeout=90) as response, temporary.open("wb") as output:
            while True:
                chunk = response.read(1024 * 1024)
                if not chunk:
                    break
                output.write(chunk)
                digest.update(chunk)
                total += len(chunk)
                if total and total % (32 * 1024 * 1024) < len(chunk):
                    print(f"  Изтеглени: {total / (1024 * 1024):.0f} MiB", flush=True)
        actual = digest.hexdigest()
        if expected_sha256 and actual.lower() != expected_sha256.lower():
            raise SetupError(
                f"SHA-256 не съвпада за {destination.name}: очакван {expected_sha256}, получен {actual}."
            )
        temporary.replace(destination)
        print(f"  SHA-256: {actual}")
        return actual
    except Exception:
        temporary.unlink(missing_ok=True)
        raise


def is_termux() -> bool:
    prefix = os.environ.get("PREFIX", "")
    return prefix.startswith("/data/data/com.termux/") and shutil.which("pkg") is not None


def is_abandoned_play_store_termux(prefix: str | None = None, apk_release: str | None = None) -> bool:
    """Detect the abandoned Google Play build before downloading large toolchains."""
    root = Path(prefix or os.environ.get("PREFIX", "/data/data/com.termux/files/usr"))
    release = apk_release if apk_release is not None else os.environ.get("TERMUX_APK_RELEASE", "")
    sources = root / "etc" / "apt" / "sources.list"
    source_text = sources.read_text(encoding="utf-8", errors="replace") if sources.is_file() else ""
    return release.upper() == "PLAY_STORE" or bool(re.search(r"termux\.net|bintray", source_text, re.IGNORECASE))


def require_termux_arm64() -> None:
    if not is_termux():
        raise SetupError("Тази опция е само за Termux. Не откривам PREFIX=/data/data/com.termux/...")
    if is_abandoned_play_store_termux():
        raise SetupError(
            "Открит е изоставеният Google Play build на Termux. Инсталирай актуален Termux от "
            "F-Droid или официалните GitHub releases: https://github.com/termux/termux-app/releases"
        )
    machine = platform.machine().lower()
    if machine not in {"aarch64", "arm64"}:
        raise SetupError(f"Termux NDK пакетът е за ARM64; открита архитектура: {machine}.")


def ensure_termux_java(skip: bool = False) -> None:
    """Use the JDK package names supported by the current Termux mirror."""
    if shutil.which("java") and shutil.which("javac"):
        return
    if skip:
        raise SetupError("Липсва Java JDK (java/javac). Премахни --skip-package-install, за да бъде инсталиран автоматично.")
    pkg = shutil.which("pkg")
    if not pkg:
        raise SetupError("Командата pkg не е налична за инсталиране на Java JDK.")
    for package in ("openjdk-17", "openjdk-21", "openjdk"):
        print(f"[Termux] Опитвам JDK пакет {package}…")
        result = subprocess.run([pkg, "install", "-y", package], check=False)
        if result.returncode == 0 and shutil.which("java") and shutil.which("javac"):
            return
    raise SetupError(
        "Не успях да инсталирам JDK от текущия Termux mirror. Изпълни termux-change-repo, "
        "избери друг mirror и опитай отново."
    )


def ensure_termux_cmake_runs(pkg: str | None = None, skip: bool = False) -> None:
    """Catch a cmake/libc++ version skew after a partial Termux upgrade.

    Termux's cmake package is built against the current libc++; if libc++ is
    left behind it fails to start with a dynamic-linker error such as
    'cannot locate symbol _ZNSt6__ndk113__hash_memoryEPKvm'. A full
    'pkg upgrade -y' updates both packages together.
    """
    cmake = shutil.which("cmake")
    if not cmake:
        return

    def probe() -> tuple[int, str]:
        result = subprocess.run(
            [cmake, "--version"],
            stdout=subprocess.PIPE,
            stderr=subprocess.PIPE,
            text=True,
            errors="replace",
        )
        return result.returncode, (result.stderr or result.stdout or "").strip()

    code, output = probe()
    if code == 0:
        return
    link_error = "cannot locate symbol" in output or "CANNOT LINK EXECUTABLE" in output
    if link_error and not skip and pkg:
        print("\n[Termux] CMake не стартира заради несъвместим libc++ (частично обновени пакети).")
        print("[Termux] Обновявам Termux пакетите с pkg upgrade -y…")
        subprocess.run([pkg, "upgrade", "-y"], check=False)
        code, output = probe()
        if code == 0:
            return
    detail = output.splitlines()[-1] if output else f"exit code {code}"
    raise SetupError(
        "CMake не може да стартира (несъвместим libc++ или повреден пакет). "
        "Изпълни 'pkg upgrade -y' и опитай отново. " + detail
    )


def install_termux_packages(skip: bool = False) -> None:
    pkg = shutil.which("pkg")
    if not pkg:
        raise SetupError("Командата pkg не е налична. Инсталирай Termux от официалния GitHub/F-Droid build.")
    if skip:
        missing = [name for name in ("cmake", "ninja", "d8", "aapt2", "apksigner", "zipalign") if not shutil.which(name)]
        if missing:
            raise SetupError("Липсват Termux инструменти: " + ", ".join(missing) + ". Премахни --no-install-termux-packages.")
        ensure_termux_java(skip=True)
        ensure_termux_cmake_runs(pkg, skip=True)
        return
    print("\n[Termux] Обновявам пакетите и инсталирам native build инструментите…")
    subprocess.run([pkg, "update", "-y"], check=True)
    subprocess.run([pkg, "install", "-y", *TERMUX_PACKAGES], check=True)
    ensure_termux_java(skip=False)
    missing = [name for name in ("cmake", "ninja", "d8", "aapt2", "apksigner", "zipalign") if not shutil.which(name)]
    if missing:
        raise SetupError("След инсталацията липсват инструменти: " + ", ".join(missing))
    ensure_termux_cmake_runs(pkg, skip=False)


def _asset_candidates(release: dict[str, Any]) -> list[dict[str, Any]]:
    assets = release.get("assets", [])
    candidates = []
    for asset in assets:
        name = str(asset.get("name", ""))
        lower = name.lower()
        if "r25c" not in lower:
            continue
        if not lower.endswith((".tar.xz", ".tar.gz", ".tgz", ".zip")):
            continue
        candidates.append(asset)
    return candidates


def select_ndk_asset(release: dict[str, Any]) -> dict[str, Any]:
    if release.get("tag_name") != NDK_TAG:
        raise SetupError(f"GitHub върна неочакван NDK release: {release.get('tag_name')!r}.")
    candidates = _asset_candidates(release)
    arch_candidates = [a for a in candidates if "aarch64" in str(a.get("name", "")).lower() or "arm64" in str(a.get("name", "")).lower()]
    if len(arch_candidates) == 1:
        return arch_candidates[0]
    # Some releases label the architecture in the release description rather
    # than the asset filename. Accept only one r25c archive when the signed
    # release metadata explicitly says that it is for AArch64.
    release_text = " ".join(str(release.get(key, "")) for key in ("name", "body", "tag_name")).lower()
    if not arch_candidates and len(candidates) == 1 and ("aarch64" in release_text or "arm64" in release_text):
        return candidates[0]
    names = [str(a.get("name")) for a in release.get("assets", [])]
    raise SetupError(
        "Не мог еднозначно да избера ARM64 NDK r25c архив от release-а. "
        f"Намерени кандидати: {[a.get('name') for a in candidates]}; всички assets: {names}. "
        "Подай --ndk-archive с проверен архив."
    )


def parse_revision(ndk_root: Path) -> str | None:
    properties = ndk_root / "source.properties"
    if not properties.is_file():
        return None
    for line in properties.read_text(encoding="utf-8", errors="replace").splitlines():
        match = re.match(r"\s*Pkg\.Revision\s*=\s*(\S+)", line)
        if match:
            return match.group(1)
    return None


def validate_ndk_root(candidate: Path, require_termux_host: bool = True) -> Path:
    toolchain = candidate / "build" / "cmake" / "android.toolchain.cmake"
    if not toolchain.is_file():
        raise SetupError(f"Липсва Android CMake toolchain: {toolchain}")
    revision = parse_revision(candidate)
    if revision != NDK_REVISION:
        raise SetupError(f"Изисква се NDK {NDK_REVISION} за runtime съвместимост с качения Balatro APK; открито: {revision or 'неизвестно'}.")
    host_dirs = sorted((candidate / "toolchains" / "llvm" / "prebuilt").glob("*"))
    if require_termux_host and not any("aarch64" in p.name or "linux-arm64" in p.name for p in host_dirs):
        raise SetupError(
            "NDK архивът няма разпознат ARM64/Bionic host toolchain. "
            f"Открити host директории: {[p.name for p in host_dirs]}"
        )
    clangs = [p / "bin" / "clang++" for p in host_dirs]
    runnable = next((p for p in clangs if p.is_file() and os.access(p, os.X_OK)), None)
    if not runnable:
        raise SetupError("NDK clang++ не е изпълним в Termux. Архивът може да е предназначен за desktop Linux.")
    try:
        probe = subprocess.run([str(runnable), "--version"], capture_output=True, text=True, timeout=30)
    except (OSError, subprocess.TimeoutExpired) as exc:
        raise SetupError(f"Не мога да стартирам NDK clang++ в Termux: {exc}") from exc
    if probe.returncode != 0:
        raise SetupError("NDK clang++ не стартира успешно в Termux: " + (probe.stderr or probe.stdout)[-1200:])
    return candidate.resolve()


def safe_extract_zip(archive_path: Path, destination: Path) -> None:
    destination.mkdir(parents=True, exist_ok=True)
    root = destination.resolve()
    with zipfile.ZipFile(archive_path) as archive:
        for item in archive.infolist():
            target = (destination / item.filename).resolve()
            if target != root and root not in target.parents:
                raise SetupError(f"Небезопасен път в ZIP: {item.filename}")
        archive.extractall(destination)


def safe_extract_tar(archive_path: Path, destination: Path) -> None:
    destination.mkdir(parents=True, exist_ok=True)
    root = destination.resolve()
    with tarfile.open(archive_path, "r:*") as archive:
        members = archive.getmembers()
        for item in members:
            target = (destination / item.name).resolve()
            if target != root and root not in target.parents:
                raise SetupError(f"Небезопасен път в TAR: {item.name}")
            if item.issym() or item.islnk():
                link_target = (target.parent / item.linkname).resolve()
                if link_target != root and root not in link_target.parents:
                    raise SetupError(f"Небезопасна символна връзка в TAR: {item.name} -> {item.linkname}")
        try:
            archive.extractall(destination, members=members, filter="data")
        except TypeError:  # Python versions without the filter argument
            archive.extractall(destination, members=members)


def find_ndk_root(extracted: Path) -> Path:
    candidates = [p.parent.parent.parent for p in extracted.rglob("android.toolchain.cmake")]
    candidates += [p.parent for p in extracted.rglob("source.properties")]
    unique = []
    for candidate in candidates:
        if candidate not in unique and (candidate / "build" / "cmake" / "android.toolchain.cmake").is_file():
            unique.append(candidate)
    for candidate in unique:
        if parse_revision(candidate) == NDK_REVISION:
            return candidate
    raise SetupError("Изтегленият архив не съдържа валиден Android NDK r25c с CMake toolchain и source.properties.")


def download_and_install_ndk(android_home: Path, archive_override: Path | None = None, expected_sha256: str | None = None, trust_unverified: bool = False) -> Path:
    ndk_parent = android_home / "ndk"
    target = ndk_parent / NDK_REVISION
    if target.exists():
        return validate_ndk_root(target)
    cache = Path.home() / ".cache" / "balatro-discord-rpc"
    cache.mkdir(parents=True, exist_ok=True)

    if archive_override:
        archive_path = archive_override.expanduser().resolve()
        if not archive_path.is_file():
            raise SetupError(f"NDK архивът не съществува: {archive_path}")
        archive_hash = hashlib.sha256(archive_path.read_bytes()).hexdigest()
        if expected_sha256 and archive_hash.lower() != expected_sha256.lower():
            raise SetupError(f"SHA-256 на --ndk-archive не съвпада: {archive_hash}")
    else:
        print(f"\n[Termux] Проверявам GitHub release {NDK_REPO}/{NDK_TAG}…")
        release = http_json(NDK_API_URL)
        asset = select_ndk_asset(release)
        archive_path = cache / str(asset["name"])
        remote_digest = str(asset.get("digest") or "")
        digest_match = re.fullmatch(r"sha256:([0-9a-fA-F]{64})", remote_digest)
        pinned_sha = expected_sha256 or (digest_match.group(1) if digest_match else None)
        if not archive_path.is_file():
            print(f"Изтеглям {asset['name']} ({asset.get('size', 0) / (1024 * 1024):.0f} MiB)…")
            archive_hash = download_file(str(asset["browser_download_url"]), archive_path, pinned_sha)
        else:
            archive_hash = hashlib.sha256(archive_path.read_bytes()).hexdigest()
            if pinned_sha and archive_hash.lower() != pinned_sha.lower():
                archive_path.unlink()
                archive_hash = download_file(str(asset["browser_download_url"]), archive_path, pinned_sha)
        if not pinned_sha:
            print("ВНИМАНИЕ: GitHub release API не предоставя SHA-256 за този asset.")
            print(f"Изчисленият SHA-256 е: {archive_hash}")
            if not trust_unverified:
                if not sys.stdin.isatty():
                    raise SetupError("Няма публикувана upstream SHA-256 сума. Стартирай интерактивно и потвърди, или подай --trust-unverified-ndk след собствена проверка.")
                answer = input("Доверяваш ли се на този GitHub release asset? Напиши TRUST за продължаване: ").strip()
                if answer != "TRUST":
                    raise SetupError("Изтеглянето е отказано, защото NDK архивът няма публикувана SHA-256 сума.")
        print(f"NDK source: {asset['browser_download_url']}")

    staging = Path(tempfile.mkdtemp(prefix="termux-ndk-r25c-", dir=str(cache)))
    try:
        if zipfile.is_zipfile(archive_path):
            safe_extract_zip(archive_path, staging)
        else:
            safe_extract_tar(archive_path, staging)
        ndk_root = find_ndk_root(staging)
        validate_ndk_root(ndk_root)
        ndk_parent.mkdir(parents=True, exist_ok=True)
        if target.exists():
            raise SetupError(f"Целевият NDK вече съществува: {target}")
        shutil.move(str(ndk_root), str(target))
        return validate_ndk_root(target)
    finally:
        shutil.rmtree(staging, ignore_errors=True)


def parse_platform_archive(repository_xml: bytes, api: int) -> tuple[str, str, str]:
    try:
        root = ET.fromstring(repository_xml)
    except ET.ParseError as exc:
        raise SetupError(f"Не мога да прочета Google Android repository XML: {exc}") from exc
    wanted = f"platforms;android-{api}"
    matches = [p for p in root.iter() if p.tag.endswith("remotePackage") and p.attrib.get("path") == wanted]
    if not matches:
        raise SetupError(f"Google SDK repository не съдържа {wanted}.")

    def revision_key(node: ET.Element) -> tuple[int, ...]:
        revision = next((c for c in node if c.tag.endswith("revision")), None)
        if revision is None:
            return (0,)
        parts = []
        for key in ("major", "minor", "micro"):
            value = next((c.text for c in revision if c.tag.endswith(key)), "0")
            parts.append(int(value or 0))
        return tuple(parts)

    package = sorted(matches, key=revision_key)[-1]
    archive = next((a for a in package.iter() if a.tag.endswith("archive")), None)
    if archive is None:
        raise SetupError(f"Няма архив за {wanted}.")
    url = next((e.text for e in archive.iter() if e.tag.endswith("url") and e.text), None)
    checksum = next((e for e in archive.iter() if e.tag.endswith("checksum") and e.text), None)
    if not url or checksum is None:
        raise SetupError(f"Липсва URL или checksum за SDK платформата {wanted}.")
    algorithm = str(checksum.attrib.get("type", "sha1")).lower()
    if algorithm not in {"sha1", "sha256"}:
        raise SetupError(f"Неподдържан checksum алгоритъм за SDK платформата: {algorithm}")
    return url, checksum.text.strip().lower(), algorithm


def install_android_platform(android_home: Path, api: int = 35, accept_license: bool = False) -> Path:
    target = android_home / "platforms" / f"android-{api}" / "android.jar"
    if target.is_file():
        return target.resolve()
    if not accept_license:
        if not sys.stdin.isatty():
            raise SetupError(f"SDK Platform android-{api} изисква потвърждение на лиценза. Подай --accept-android-sdk-license.")
        print("\nПреди изтеглянето на Android SDK Platform трябва да приемеш лиценза на Android SDK.")
        print("Условия: https://developer.android.com/studio/terms")
        if input("Напиши ACCEPT за приемане на лиценза и продължаване: ").strip() != "ACCEPT":
            raise SetupError("Android SDK лицензът не беше приет.")

    print(f"\n[Termux] Извличам официалния Google Android SDK Platform {api} (само android.jar)…")
    repository = urllib.request.Request(ANDROID_REPOSITORY_URL, headers={"User-Agent": USER_AGENT})
    try:
        with urllib.request.urlopen(repository, timeout=60) as response:
            xml_data = response.read()
    except OSError as exc:
        raise SetupError(f"Не мога да достъпя Google Android SDK repository: {exc}") from exc
    url, expected, algorithm = parse_platform_archive(xml_data, api)
    archive_url = url if url.startswith("https://") else "https://dl.google.com/android/repository/" + url
    archive_path = Path.home() / ".cache" / "balatro-discord-rpc" / Path(url).name
    archive_path.parent.mkdir(parents=True, exist_ok=True)
    actual = download_file(archive_url, archive_path)
    digest = hashlib.new(algorithm, archive_path.read_bytes()).hexdigest()
    if digest.lower() != expected.lower():
        archive_path.unlink(missing_ok=True)
        raise SetupError(f"Google SDK platform checksum mismatch ({algorithm}): expected {expected}, got {digest}")

    staging = Path(tempfile.mkdtemp(prefix=f"android-platform-{api}-", dir=str(archive_path.parent)))
    try:
        safe_extract_zip(archive_path, staging)
        candidates = list(staging.rglob("android.jar"))
        if len(candidates) != 1:
            raise SetupError(f"Очаквах един android.jar в Google архива, открих {len(candidates)}.")
        platform_dir = candidates[0].parent
        destination = android_home / "platforms" / f"android-{api}"
        destination.parent.mkdir(parents=True, exist_ok=True)
        temporary_destination = destination.with_name(destination.name + ".staging")
        if temporary_destination.exists():
            shutil.rmtree(temporary_destination)
        shutil.copytree(platform_dir, temporary_destination)
        if destination.exists():
            shutil.rmtree(destination)
        temporary_destination.replace(destination)
        if not (destination / "android.jar").is_file():
            raise SetupError("Android SDK platform не е инсталирана успешно.")
        return (destination / "android.jar").resolve()
    finally:
        shutil.rmtree(staging, ignore_errors=True)


def setup_termux(android_home: Path | None = None, ndk_override: Path | None = None, ndk_archive: Path | None = None,
                 android_api: int = 35, install_packages: bool = True, accept_android_license: bool = False,
                 ndk_sha256: str | None = None, trust_unverified_ndk: bool = False) -> TermuxEnvironment:
    require_termux_arm64()
    install_termux_packages(skip=not install_packages)
    home = (android_home or Path(os.environ.get("ANDROID_HOME", Path.home() / "android-sdk"))).expanduser().resolve()
    home.mkdir(parents=True, exist_ok=True)
    # Ask for the SDK platform license before the larger NDK download.
    android_jar = install_android_platform(home, android_api, accept_android_license)
    if ndk_override:
        ndk = validate_ndk_root(ndk_override.expanduser().resolve())
    else:
        ndk = download_and_install_ndk(home, ndk_archive, ndk_sha256, trust_unverified_ndk)
    d8 = shutil.which("d8")
    cmake = shutil.which("cmake")
    ninja = shutil.which("ninja")
    if not d8 or not cmake or not ninja:
        raise SetupError("Липсва d8, CMake или Ninja. Инсталирай Termux пакетите отново.")
    os.environ["ANDROID_HOME"] = str(home)
    os.environ["ANDROID_SDK_ROOT"] = str(home)
    os.environ["ANDROID_NDK_HOME"] = str(ndk)
    os.environ["ANDROID_NDK_ROOT"] = str(ndk)
    os.environ.setdefault("CMAKE_GENERATOR", "Ninja")
    return TermuxEnvironment(home, ndk, android_jar, Path(d8).resolve(), cmake, ninja)


def main() -> int:
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--android-home", type=Path, default=Path(os.environ.get("ANDROID_HOME", Path.home() / "android-sdk")))
    parser.add_argument("--ndk", type=Path, help="Use an already extracted NDK r25c (must run on Termux ARM64).")
    parser.add_argument("--ndk-archive", type=Path, help="Use a local Termux NDK r25c archive instead of downloading the pinned GitHub release.")
    parser.add_argument("--ndk-sha256", help="Expected SHA-256 for a local or downloaded NDK archive.")
    parser.add_argument("--android-api", type=int, default=35)
    parser.add_argument("--no-install-packages", action="store_true")
    parser.add_argument("--accept-android-sdk-license", action="store_true")
    parser.add_argument("--trust-unverified-ndk", action="store_true", help="Allow a release asset that does not publish an upstream SHA-256 digest; use only after checking the source.")
    args = parser.parse_args()
    env = setup_termux(
        args.android_home, args.ndk, args.ndk_archive, args.android_api,
        not args.no_install_packages, args.accept_android_sdk_license,
        args.ndk_sha256, args.trust_unverified_ndk,
    )
    print("\nУспешна Termux подготовка:")
    print(f"  ANDROID_HOME={env.android_home}")
    print(f"  ANDROID_NDK_HOME={env.ndk_root}")
    print(f"  android.jar={env.android_jar}")
    print(f"  d8={env.d8}")
    print(f"  cmake={env.cmake}")
    print(f"  ninja={env.ninja}")
    return 0


if __name__ == "__main__":
    try:
        raise SystemExit(main())
    except SetupError as exc:
        raise SystemExit(f"ERROR: [Termux setup] {exc}")
    except subprocess.CalledProcessError as exc:
        raise SystemExit(f"ERROR: [Termux setup] команда завърши с код {exc.returncode}: {exc.cmd}")
