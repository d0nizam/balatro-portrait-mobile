#!/usr/bin/env python3
"""Inject Discord Social SDK into the unsigned APK just before upstream signing.

This orchestrator is called automatically by the patched balatro-portrait-mobile
_sign_apk() function. It uses the SDK staged under discord-rpc/vendor and the
native/D8 outputs produced by prepare_discord.py.
"""
from __future__ import annotations

import argparse
import hashlib
import json
import os
import shutil
import subprocess
import sys
import tempfile
import zipfile
from pathlib import Path

TOOLS_DIR = Path(__file__).resolve().parent
if str(TOOLS_DIR) not in sys.path:
    sys.path.insert(0, str(TOOLS_DIR))

import add_dex_payload  # noqa: E402
import inject_apk  # noqa: E402

MARKER = "assets/balatro-discord-rpc-build.json"


def fail(message: str) -> "NoReturn":
    raise SystemExit(f"ERROR: [Balatro Discord RPC] {message}")


def sha256_file(path: Path) -> str:
    digest = hashlib.sha256()
    with path.open("rb") as stream:
        for chunk in iter(lambda: stream.read(1024 * 1024), b""):
            digest.update(chunk)
    return digest.hexdigest()


def load_json(path: Path) -> dict:
    try:
        value = json.loads(path.read_text(encoding="utf-8"))
    except (OSError, json.JSONDecodeError) as exc:
        fail(f"Cannot read metadata {path}: {exc}")
    if not isinstance(value, dict):
        fail(f"Metadata must be a JSON object: {path}")
    return value


def resolve_java(value: str) -> str:
    candidate = Path(value).expanduser()
    if candidate.is_file():
        return str(candidate.resolve())
    found = shutil.which(value)
    if found:
        return found
    fail(f"Java executable from upstream build.py was not found: {value}")


def java_environment(java: str) -> dict[str, str]:
    env = os.environ.copy()
    java_path = Path(java).resolve()
    candidates = [java_path.parent]
    # Some builders store JAVA_HOME instead of a java executable path.
    if java_path.name.lower() in ("java", "java.exe"):
        candidates.append(java_path.parent)
    current = env.get("PATH", "")
    prefixes = [str(p) for p in candidates if p.is_dir()]
    env["PATH"] = os.pathsep.join(prefixes + ([current] if current else []))
    if java_path.name.lower() in ("java", "java.exe"):
        env.setdefault("JAVA_HOME", str(java_path.parent.parent))
    return env


def find_apktool_jar(repo_root: Path, workdir: Path, explicit: str | None) -> Path | None:
    candidates: list[Path] = []
    for value in (explicit, os.environ.get("BALATRO_DISCORD_RPC_APKTOOL_JAR"), os.environ.get("APKTOOL_JAR")):
        if value:
            candidates.append(Path(value).expanduser())
    preferred_names = ("apktool.jar", "apktool_2.9.3.jar", "apktool_2.10.0.jar")
    roots = [workdir, repo_root, repo_root / "tools", repo_root / "balatro-mobile-maker"]
    for root in roots:
        for name in preferred_names:
            candidates.append(root / name)
    checked: set[Path] = set()
    for candidate in candidates:
        try:
            path = candidate.resolve()
        except OSError:
            continue
        if path in checked or not path.is_file() or path.suffix.lower() != ".jar":
            continue
        checked.add(path)
        try:
            with zipfile.ZipFile(path) as archive:
                names = archive.namelist()
            if any(name.startswith("brut/androlib/") for name in names):
                return path
        except (OSError, zipfile.BadZipFile):
            continue

    # Search only expected build locations, avoiding an expensive full home scan.
    for root in roots:
        if not root.is_dir():
            continue
        for path in root.glob("**/*apktool*.jar"):
            if path.resolve() in checked or not path.is_file():
                continue
            try:
                with zipfile.ZipFile(path) as archive:
                    if any(name.startswith("brut/androlib/") for name in archive.namelist()):
                        return path.resolve()
            except (OSError, zipfile.BadZipFile):
                continue
    return None


def apktool_command(explicit: str | None, jar: Path | None, java: str) -> list[str]:
    value = explicit or os.environ.get("BALATRO_DISCORD_RPC_APKTOOL")
    if value:
        path = Path(value).expanduser()
        if path.is_file():
            if path.suffix.lower() == ".jar":
                return [java, "-jar", str(path.resolve())]
            return [str(path.resolve())]
        found = shutil.which(value)
        if found:
            return [found]
        fail(f"APKTool executable was not found: {value}")
    if jar:
        return [java, "-jar", str(jar)]
    found = shutil.which("apktool")
    if found:
        return [found]
    fail(
        "APKTool was not found. The LMM build should have downloaded apktool.jar; "
        "set BALATRO_DISCORD_RPC_APKTOOL_JAR or pass --apktool-jar to its path."
    )


def resolve_android_tools(repo_root: Path, discord_root: Path, manifest: dict) -> tuple[Path, str, Path]:
    android_jar_value = manifest.get("android_jar")
    d8_value = manifest.get("d8")
    sdk_roots: list[Path] = []
    for value in (manifest.get("android_sdk_root"), os.environ.get("ANDROID_SDK_ROOT"), os.environ.get("ANDROID_HOME")):
        if value:
            path = Path(value).expanduser()
            if path not in sdk_roots:
                sdk_roots.append(path)
    sdk_roots.extend([Path.home() / "Android" / "Sdk", Path.home() / "Library" / "Android" / "sdk"])

    android_jar = Path(android_jar_value).expanduser() if android_jar_value else None
    if not android_jar or not android_jar.is_file():
        platform_candidates = []
        for sdk in sdk_roots:
            platforms = sdk / "platforms"
            if platforms.is_dir():
                for folder in platforms.glob("android-*" ):
                    candidate = folder / "android.jar"
                    if candidate.is_file():
                        platform_candidates.append((folder.name, candidate))
        if not platform_candidates:
            fail("Android platform android.jar not found. Install Android SDK Platform 35 (or API 24+) and rerun prepare_discord.py.")
        android_jar = sorted(platform_candidates, key=lambda item: item[0])[-1][1]
    android_jar = android_jar.resolve()

    d8 = Path(d8_value).expanduser() if d8_value else None
    if not d8 or not d8.is_file():
        candidates = []
        for sdk in sdk_roots:
            build_tools = sdk / "build-tools"
            if build_tools.is_dir():
                for folder in build_tools.iterdir():
                    for name in ("d8", "d8.bat", "d8.exe"):
                        candidate = folder / name
                        if candidate.is_file():
                            candidates.append((folder.name, candidate))
        if not candidates:
            found = shutil.which("d8")
            if not found:
                fail("Android D8 tool not found. Install Android SDK Build Tools 35.0.0 or rerun prepare_discord.py.")
            d8 = Path(found)
        else:
            d8 = sorted(candidates, key=lambda item: item[0])[-1][1]
    d8 = d8.resolve()

    native_value = manifest.get("native_output")
    native_root = Path(native_value).expanduser() if native_value else discord_root / "build" / "discord-rpc" / "native"
    if not native_root.is_absolute():
        native_root = (repo_root / native_root).resolve()
    else:
        native_root = native_root.resolve()
    if not native_root.is_dir():
        fail(f"Native SDK output is missing: {native_root}. Run prepare_discord.py first.")
    return android_jar, str(d8), native_root


def add_build_marker(apk: Path, payload: dict) -> None:
    marker_bytes = (json.dumps(payload, ensure_ascii=False, indent=2, sort_keys=True) + "\n").encode("utf-8")
    temporary = apk.with_suffix(apk.suffix + ".marker.tmp")
    try:
        with zipfile.ZipFile(apk, "r") as source, zipfile.ZipFile(temporary, "w") as output:
            if MARKER in source.namelist():
                fail("Input APK already contains the Discord RPC marker. Start from a clean unsigned base APK to avoid double injection.")
            for info in source.infolist():
                if add_dex_payload.is_signature_entry(info.filename):
                    continue
                output.writestr(info, source.read(info))
            marker_info = zipfile.ZipInfo(MARKER)
            marker_info.compress_type = zipfile.ZIP_DEFLATED
            marker_info.external_attr = 0o100644 << 16
            output.writestr(marker_info, marker_bytes)
        temporary.replace(apk)
    except Exception:
        temporary.unlink(missing_ok=True)
        raise


def validate_injected_apk(apk: Path, native_root: Path, dex_names: list[str]) -> None:
    try:
        with zipfile.ZipFile(apk, "r") as archive:
            names = set(archive.namelist())
            bad_entry = archive.testzip()
            if bad_entry:
                fail(f"ZIP integrity check failed for APK entry {bad_entry}")
            if "AndroidManifest.xml" not in names:
                fail("Rebuilt APK has no AndroidManifest.xml")
            if MARKER not in names:
                fail("Rebuilt APK is missing the Discord integration build marker")
            dex_payloads = []
            for dex_name in dex_names:
                if dex_name not in names:
                    fail(f"DEX payload missing from rebuilt APK: {dex_name}")
                dex_payloads.append(archive.read(dex_name))
            if not any(b"DiscordRpcBootstrap" in payload for payload in dex_payloads):
                fail("No injected DEX entry contains DiscordRpcBootstrap")
            expected_libs = []
            for abi_dir in sorted(p for p in native_root.iterdir() if p.is_dir()):
                for lib in sorted(abi_dir.glob("*.so")):
                    expected_libs.append(f"lib/{abi_dir.name}/{lib.name}")
            missing = [name for name in expected_libs if name not in names]
            if missing:
                fail("Rebuilt APK is missing native libraries: " + ", ".join(missing))
    except zipfile.BadZipFile as exc:
        fail(f"Rebuilt APK is not a valid ZIP/APK: {exc}")


def run_command(command: list[str], cwd: Path, env: dict[str, str]) -> None:
    if os.name == "nt" and command and str(command[0]).lower().endswith((".bat", ".cmd")):
        command = ["cmd.exe", "/c"] + command
    print("+", " ".join(map(str, command)))
    subprocess.run(command, cwd=str(cwd), env=env, check=True)


def run_hook(args: argparse.Namespace) -> int:
    repo_root = args.repo_root.expanduser().resolve()
    discord_root = repo_root / "discord-rpc"
    apk = args.apk.expanduser().resolve()
    workdir = args.workdir.expanduser().resolve()
    java = resolve_java(args.java)
    if not apk.is_file():
        fail(f"Unsigned base APK not found: {apk}")
    if not workdir.is_dir():
        fail(f"Upstream WORKDIR does not exist: {workdir}")
    aar = discord_root / "vendor" / "discord_partner_sdk.aar"
    metadata_path = discord_root / "vendor" / "discord_sdk_info.json"
    prep_manifest = discord_root / "build" / "discord-rpc" / "prepare_manifest.json"
    if not aar.is_file():
        fail(f"Official Discord SDK AAR missing: {aar}")
    if not metadata_path.is_file():
        fail(f"SDK metadata missing: {metadata_path}. Run prepare_discord.py --sdk <official-sdk.zip> first.")
    if not prep_manifest.is_file():
        fail(f"Build preparation manifest missing: {prep_manifest}. Run prepare_discord.py before building the APK.")

    sdk_info = load_json(metadata_path)
    prep = load_json(prep_manifest)
    aar_hash = sha256_file(aar)
    expected_hash = sdk_info.get("sha256")
    prepared_hash = prep.get("aar_sha256")
    if not expected_hash or aar_hash != expected_hash:
        fail("The staged Discord AAR SHA-256 does not match discord_sdk_info.json; restage the official SDK.")
    if prepared_hash and prepared_hash != aar_hash:
        fail("The AAR changed after native compilation. Re-run prepare_discord.py so Java and native payloads use the same SDK version.")

    android_jar, d8, native_root = resolve_android_tools(repo_root, discord_root, prep)
    apktool_jar = find_apktool_jar(repo_root, workdir, args.apktool_jar)
    apktool = apktool_command(args.apktool, apktool_jar, java)
    env = java_environment(java)

    # Work in a private temporary directory. The original base APK is not
    # replaced unless decode, inject, rebuild, DEX append and validation all pass.
    with tempfile.TemporaryDirectory(prefix="balatro-discord-rpc-hook-", dir=str(workdir)) as temp_name:
        temp = Path(temp_name)
        decoded = temp / "decoded"
        rebuilt = temp / "balatro-discord-rebuilt.apk"
        dex_dir = temp / "dex-payload"

        run_command(apktool + ["d", "-f", str(apk), "-o", str(decoded)], cwd=workdir, env=env)
        inject = [
            sys.executable, str(discord_root / "tools" / "inject_apk.py"),
            "--decoded-apk", str(decoded),
            "--aar", str(aar),
            "--native-root", str(native_root),
            "--android-jar", str(android_jar),
            "--d8", str(d8),
            "--dex-output", str(dex_dir),
        ]
        run_command(inject, cwd=repo_root, env=env)

        build = apktool + ["b", str(decoded), "-f", "-o", str(rebuilt)]
        if args.aapt2:
            build.extend(["--use-aapt2", "-a", str(Path(args.aapt2).expanduser().resolve())])
        run_command(build, cwd=workdir, env=env)
        dex_names = add_dex_payload.add_dex(rebuilt, dex_dir)
        payload = {
            "integration": "Balatro Discord RPC",
            "schema": 1,
            "discord_sdk_sha256": aar_hash,
            "abis": sorted(p.name for p in native_root.iterdir() if p.is_dir()),
            "dex_entries": dex_names,
            "application_id_configured_at_runtime": True,
        }
        add_build_marker(rebuilt, payload)
        validate_injected_apk(rebuilt, native_root, dex_names)

        # Atomic same-filesystem replacement. Upstream signing runs afterwards.
        os.replace(rebuilt, apk)

    print("[Balatro Discord RPC] APK payload injection completed successfully.")
    print("[Balatro Discord RPC] The upstream build.py will now align/sign this APK as usual.")
    return 0


def main() -> int:
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--repo-root", required=True, type=Path, help="balatro-portrait-mobile checkout root")
    parser.add_argument("--apk", required=True, type=Path, help="Unsigned APK generated by upstream build.py")
    parser.add_argument("--workdir", required=True, type=Path, help="Upstream WORKDIR containing balatro.apk")
    parser.add_argument("--java", required=True, help="Java executable selected by upstream build.py")
    parser.add_argument("--apktool", help="Optional APKTool executable/JAR override")
    parser.add_argument("--apktool-jar", help="Optional APKTool JAR override")
    parser.add_argument("--aapt2", help="Optional aapt2 executable for apktool rebuild (used by Termux hook)")
    args = parser.parse_args()
    return run_hook(args)


if __name__ == "__main__":
    try:
        raise SystemExit(main())
    except subprocess.CalledProcessError as exc:
        raise SystemExit(f"ERROR: [Balatro Discord RPC] command failed with exit code {exc.returncode}: {exc.cmd}")
