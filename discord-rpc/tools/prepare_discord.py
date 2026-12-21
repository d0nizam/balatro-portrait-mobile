#!/usr/bin/env python3
"""Stage Discord Social SDK and build the Android bridge for Balatro.

Desktop mode uses a conventional Android SDK/NDK installation. Termux mode
uses Termux host tools, an ARM64-hosted NDK r25c, and the official Google SDK
platform stub without relying on Android Studio or x86_64 SDK executables.
"""
from __future__ import annotations

import argparse
import json
import os
import shutil
import subprocess
import sys
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]
DEFAULT_AAR = ROOT / "vendor" / "discord_partner_sdk.aar"
DEFAULT_METADATA = ROOT / "vendor" / "discord_sdk_info.json"
DEFAULT_ABIS = ("arm64-v8a",)
DEFAULT_NDK_PACKAGE = "ndk;25.2.9519653"
DEFAULT_CMAKE_PACKAGE = "cmake;3.22.1"
DEFAULT_PLATFORM_PACKAGE = "platforms;android-35"
DEFAULT_BUILD_TOOLS_PACKAGE = "build-tools;35.0.0"


def fail(message: str) -> "NoReturn":
    raise SystemExit(f"ERROR: {message}")


def discover_sdk_root(explicit: Path | None) -> Path:
    candidates: list[Path] = []
    if explicit:
        candidates.append(explicit.expanduser())
    for key in ("ANDROID_SDK_ROOT", "ANDROID_HOME"):
        value = os.environ.get(key)
        if value:
            candidates.append(Path(value).expanduser())
    candidates.extend([Path.home() / "Android" / "Sdk", Path.home() / "Library" / "Android" / "sdk"])
    for candidate in candidates:
        if candidate.exists() or candidate.parent.exists():
            return candidate.resolve()
    return candidates[0].resolve()


def configure_sdk_environment(sdk_root: Path) -> None:
    value = str(sdk_root.expanduser().resolve())
    os.environ["ANDROID_SDK_ROOT"] = value
    os.environ.setdefault("ANDROID_HOME", value)


def find_sdkmanager(sdk_root: Path) -> str:
    found = shutil.which("sdkmanager")
    if found:
        return found
    roots = [sdk_root / "cmdline-tools"]
    for tools_root in roots:
        if tools_root.is_dir():
            versions = sorted((p for p in tools_root.iterdir() if p.is_dir()), reverse=True)
            for version in versions:
                candidate = version / "bin" / "sdkmanager"
                if candidate.is_file():
                    return str(candidate)
    fail("Android sdkmanager not found. Install Android SDK Command-line Tools first.")


def install_android_tools(sdk_root: Path, sdkmanager: str) -> None:
    packages = [DEFAULT_NDK_PACKAGE, DEFAULT_CMAKE_PACKAGE, DEFAULT_PLATFORM_PACKAGE, DEFAULT_BUILD_TOOLS_PACKAGE]
    prefix = [sdkmanager, f"--sdk_root={sdk_root}"]
    print("\nAccept Android SDK licenses when prompted; they are not accepted automatically.")
    subprocess.run(prefix + ["--licenses"], check=True)
    subprocess.run(prefix + ["--install"] + packages, check=True)
    configure_sdk_environment(sdk_root)


def discover_ndk(explicit: Path | None) -> Path:
    candidates: list[Path] = []
    if explicit:
        candidates.append(explicit.expanduser())
    for key in ("ANDROID_NDK_HOME", "ANDROID_NDK_ROOT"):
        value = os.environ.get(key)
        if value:
            candidates.append(Path(value).expanduser())
    sdk_roots = [os.environ.get("ANDROID_SDK_ROOT"), os.environ.get("ANDROID_HOME"), str(Path.home() / "Android" / "Sdk")]
    for raw in sdk_roots:
        if raw:
            ndk_root = Path(raw).expanduser() / "ndk"
            if ndk_root.is_dir():
                candidates.extend(sorted((p for p in ndk_root.iterdir() if p.is_dir()), reverse=True))
    for candidate in candidates:
        if (candidate / "build" / "cmake" / "android.toolchain.cmake").is_file():
            return candidate.resolve()
    fail("Android NDK not found. Set ANDROID_NDK_HOME/ANDROID_NDK_ROOT or pass --ndk.")


def discover_cmake(explicit: str | None, sdk_roots: list[Path]) -> str:
    if explicit:
        return explicit
    found = shutil.which("cmake")
    if found:
        return found
    for sdk in sdk_roots:
        cmake_root = sdk / "cmake"
        if cmake_root.is_dir():
            for version in sorted((p for p in cmake_root.iterdir() if p.is_dir()), reverse=True):
                candidate = version / "bin" / "cmake"
                if candidate.is_file():
                    return str(candidate)
    fail("CMake not found. Install CMake from Android SDK Manager or pass --cmake.")


def sdk_roots_from_env() -> list[Path]:
    result: list[Path] = []
    for key in ("ANDROID_SDK_ROOT", "ANDROID_HOME"):
        raw = os.environ.get(key)
        if raw:
            root = Path(raw).expanduser()
            if root not in result:
                result.append(root)
    return result


def stage_sdk(args: argparse.Namespace) -> Path:
    aar = DEFAULT_AAR
    if args.sdk and args.sdk_url:
        fail("Pass either --sdk or --sdk-url, not both.")
    env_url = os.environ.get("BALATRO_DISCORD_SDK_URL", "").strip()
    sdk_url = args.sdk_url or ("" if args.sdk else env_url)
    expected_sha256 = args.expected_sha256 or os.environ.get("BALATRO_DISCORD_SDK_SHA256", "").strip() or None
    if args.sdk or sdk_url:
        stage_script = str(ROOT / "tools" / "stage_discord_sdk.py")
        if sdk_url:
            command = [sys.executable, stage_script, "--url", sdk_url, "--output", str(aar)]
        else:
            command = [sys.executable, stage_script, str(args.sdk.expanduser().resolve()), "--output", str(aar)]
        if expected_sha256:
            command.extend(["--expected-sha256", expected_sha256])
        if args.force:
            command.append("--force")
        print("\n[1/3] Stage and validate Discord SDK AAR")
        subprocess.run(command, check=True)
    elif not aar.is_file():
        fail(
            f"Discord AAR not staged: {aar}. Provide the official SDK with --sdk <zip|folder|aar>, "
            "fetch a private artifact with --sdk-url <https-url> (or BALATRO_DISCORD_SDK_URL) and "
            "BALATRO_DISCORD_SDK_TOKEN, or stage the AAR once in discord-rpc/vendor/."
        )
    else:
        print(f"Using previously staged SDK AAR: {aar}")
    if not aar.is_file() or not DEFAULT_METADATA.is_file():
        fail("SDK staging did not produce both discord_partner_sdk.aar and discord_sdk_info.json; rerun with --sdk or --sdk-url.")
    return aar


def main() -> int:
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--sdk", type=Path, help="One-time Discord SDK ZIP/folder/AAR from Developer Portal or a private artifact. Omit if the AAR is already staged.")
    parser.add_argument("--sdk-url", help="HTTPS URL of a private SDK artifact (ZIP or AAR); bearer token from BALATRO_DISCORD_SDK_TOKEN. Or set BALATRO_DISCORD_SDK_URL.")
    parser.add_argument("--ndk", type=Path, help="Android NDK root. In Termux, it must be NDK r25c built for ARM64/Bionic.")
    parser.add_argument("--sdk-root", type=Path, help="Android SDK root (desktop mode), or Android home (Termux mode).")
    parser.add_argument("--install-android-tools", action="store_true", help="Desktop mode only: use sdkmanager to install NDK/CMake/platform/build-tools.")
    parser.add_argument("--cmake", help="CMake executable; auto-detected when omitted.")
    parser.add_argument("--abi", action="append", dest="abis", help="Target ABI; repeatable (default: arm64-v8a).")
    parser.add_argument("--reference-apk", type=Path, help="Base Balatro APK; Termux mode requires it to exact-match libc++_shared.so.")
    parser.add_argument("--expected-sha256", help="Optional SHA-256 pin for the staged Discord AAR (or BALATRO_DISCORD_SDK_SHA256).")
    parser.add_argument("--force", action="store_true", help="Allow replacing a previously staged AAR.")
    parser.add_argument("--termux", action="store_true", help="Prepare native build tools directly in Termux ARM64 (no Android Studio/desktop SDK binaries).")
    parser.add_argument("--ndk-archive", type=Path, help="Local Termux NDK r25c archive; otherwise a compatible GitHub release is downloaded.")
    parser.add_argument("--ndk-sha256", help="Expected SHA-256 for --ndk-archive or downloaded NDK release asset.")
    parser.add_argument("--android-api", type=int, default=35, help="Android SDK platform API used for Java compilation (default: 35).")
    parser.add_argument("--no-install-termux-packages", action="store_true", help="Do not run pkg install; require Termux tools to already exist.")
    parser.add_argument("--accept-android-sdk-license", action="store_true", help="Explicitly accept Google's Android SDK license without an interactive prompt.")
    parser.add_argument("--trust-unverified-ndk", action="store_true", help="Allow a release archive if GitHub does not publish an upstream SHA-256 digest.")
    args = parser.parse_args()

    aar = stage_sdk(args)
    metadata = json.loads(DEFAULT_METADATA.read_text(encoding="utf-8"))
    available_abis = set(metadata.get("android_abis", []))
    abis = args.abis or list(DEFAULT_ABIS)
    missing = [abi for abi in abis if abi not in available_abis]
    if missing:
        fail(f"Discord SDK AAR does not include requested ABI(s) {missing}. Available: {sorted(available_abis)}")

    if args.termux:
        if args.abis and any(abi != "arm64-v8a" for abi in abis):
            fail("Termux mode currently targets arm64-v8a only.")
        if not args.reference_apk:
            fail("Termux mode requires --reference-apk so the selected NDK libc++_shared.so can be matched exactly to the base Balatro APK.")
        if not args.reference_apk.expanduser().is_file():
            fail(f"Reference APK not found: {args.reference_apk}")
        print("\n[2/3] Prepare Termux ARM64 toolchain")
        from termux_setup import SetupError, setup_termux
        try:
            env = setup_termux(
                android_home=args.sdk_root,
                ndk_override=args.ndk,
                ndk_archive=args.ndk_archive,
                android_api=args.android_api,
                install_packages=not args.no_install_termux_packages,
                accept_android_license=args.accept_android_sdk_license,
                ndk_sha256=args.ndk_sha256,
                trust_unverified_ndk=args.trust_unverified_ndk,
            )
        except SetupError as exc:
            fail(str(exc))
        sdk_root, ndk, cmake = env.android_home, env.ndk_root, env.cmake
        android_jar, d8_path = env.android_jar, env.d8
        os.environ["CMAKE_GENERATOR"] = "Ninja"
    else:
        print("\n[2/3] Locate Android SDK, NDK and CMake")
        sdk_root = discover_sdk_root(args.sdk_root)
        configure_sdk_environment(sdk_root)
        if args.install_android_tools:
            sdkmanager = find_sdkmanager(sdk_root)
            print(f"Installing desktop Android build components into {sdk_root} using {sdkmanager}")
            install_android_tools(sdk_root, sdkmanager)
        ndk = discover_ndk(args.ndk)
        roots = sdk_roots_from_env()
        if sdk_root not in roots:
            roots.append(sdk_root)
        cmake = discover_cmake(args.cmake, roots)
        android_jar = sdk_root / "platforms" / "android-35" / "android.jar"
        d8_candidates = [sdk_root / "build-tools" / "35.0.0" / name for name in ("d8", "d8.bat", "d8.exe")]
        d8_path = next((p for p in d8_candidates if p.is_file()), None)

    print(f"NDK:   {ndk}")
    print(f"CMake: {cmake}")
    print(f"ABIs:  {', '.join(abis)}")

    print("\n[3/3] Compile Discord bridge and stage native libraries")
    command = [sys.executable, str(ROOT / "tools" / "build_native.py"), "--aar", str(aar), "--ndk", str(ndk), "--cmake", cmake]
    for abi in abis:
        command.extend(["--abi", abi])
    if args.reference_apk:
        command.extend(["--reference-apk", str(args.reference_apk.expanduser().resolve())])
    subprocess.run(command, check=True)

    native_root = ROOT / "build" / "discord-rpc" / "native"
    for abi in abis:
        for name in ("libbalatro_discord_rpc.so", "libdiscord_partner_sdk.so"):
            path = native_root / abi / name
            if not path.is_file():
                fail(f"Native output incomplete for {abi}: expected {path}")
    summary = {
        "aar_sha256": metadata.get("sha256"),
        "android_abis": abis,
        "native_output": str(native_root),
        "sdk_source": metadata.get("source"),
        "android_sdk_root": str(sdk_root),
        "android_jar": str(android_jar) if android_jar.is_file() else None,
        "d8": str(d8_path) if d8_path and d8_path.is_file() else None,
        "reference_apk": str(args.reference_apk.expanduser().resolve()) if args.reference_apk else None,
        "termux": bool(args.termux),
        "ndk_revision": "25.2.9519653" if args.termux else None,
    }
    summary_path = ROOT / "build" / "discord-rpc" / "prepare_manifest.json"
    summary_path.parent.mkdir(parents=True, exist_ok=True)
    summary_path.write_text(json.dumps(summary, indent=2) + "\n", encoding="utf-8")

    if not android_jar.is_file() or not d8_path or not d8_path.is_file():
        fail("Android android.jar or D8 is missing. In Termux install the d8 package and Android SDK platform;35.")
    print("\nSUCCESS: Discord native dependencies are prepared.")
    print(f"  Native output: {native_root}")
    print(f"  Android JAR:   {android_jar}")
    print(f"  D8:            {d8_path}")
    print(f"  Manifest:      {summary_path}")
    print("Run the project's existing build.py; the installed pre-sign hook injects the payload automatically.")
    return 0


if __name__ == "__main__":
    try:
        raise SystemExit(main())
    except subprocess.CalledProcessError as exc:
        raise SystemExit(f"ERROR: command failed with exit code {exc.returncode}: {exc.cmd}")
