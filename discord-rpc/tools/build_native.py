#!/usr/bin/env python3
"""Build the Discord/Lua JNI bridge from Discord's privately obtained Android AAR.

The Discord Social SDK binary is intentionally not shipped in this repository.
Download discord_partner_sdk.aar from your own Discord Developer Portal account.
"""
from __future__ import annotations

import argparse
import os
import shutil
import subprocess
import zipfile
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]
DEFAULT_ABIS = ("arm64-v8a",)

ABI_TO_TRIPLE = {
    "arm64-v8a": "aarch64-linux-android",
    "armeabi-v7a": "arm-linux-androideabi",
    "x86": "i686-linux-android",
    "x86_64": "x86_64-linux-android",
}

def ndk_shared_cpp_runtime(ndk: Path, abi: str) -> Path:
    triple = ABI_TO_TRIPLE.get(abi)
    if not triple:
        fail(f"Unsupported Android ABI: {abi}")
    matches = sorted((ndk / "toolchains" / "llvm" / "prebuilt").glob(f"*/sysroot/usr/lib/{triple}/libc++_shared.so"))
    if not matches:
        fail(f"Could not find NDK libc++_shared.so for {abi}; the bridge uses the shared C++ runtime.")
    return matches[0]


def fail(message: str) -> None:
    raise SystemExit(f"ERROR: {message}")


def run(command: list[str], cwd: Path | None = None) -> None:
    print("+", " ".join(map(str, command)))
    result = subprocess.run(command, cwd=str(cwd) if cwd else None)
    if result.returncode:
        fail(f"Command failed with exit code {result.returncode}: {command[0]}")


def safe_extract_aar(aar: Path, destination: Path) -> list[str]:
    destination.mkdir(parents=True, exist_ok=True)
    extracted: list[str] = []
    with zipfile.ZipFile(aar) as archive:
        for entry in archive.infolist():
            target = (destination / entry.filename).resolve()
            if destination.resolve() not in target.parents and target != destination.resolve():
                fail(f"Unsafe path in AAR: {entry.filename}")
            if entry.is_dir():
                target.mkdir(parents=True, exist_ok=True)
                continue
            target.parent.mkdir(parents=True, exist_ok=True)
            with archive.open(entry) as src, target.open("wb") as dst:
                shutil.copyfileobj(src, dst)
            extracted.append(entry.filename)
    return extracted


def reference_runtime_from_apk(apk: Path, abi: str) -> bytes | None:
    """Return libc++_shared.so from a reference APK for exact runtime matching."""
    if not apk.is_file():
        fail(f"Reference APK not found: {apk}")
    member = f"lib/{abi}/libc++_shared.so"
    try:
        with zipfile.ZipFile(apk) as archive:
            try:
                return archive.read(member)
            except KeyError:
                fail(f"Reference APK has no {member}; pass the base APK built from the same LÖVE shell or omit --reference-apk.")
    except zipfile.BadZipFile:
        fail(f"Reference APK is not a valid ZIP/APK: {apk}")


def sdk_library_paths(sdk_root: Path, abi: str) -> list[Path]:
    candidates = [
        sdk_root / "prefab" / "modules" / "discord_partner_sdk" / "libs" / f"android.{abi}",
        sdk_root / "jni" / abi,
        sdk_root / "lib" / abi,
    ]
    found: list[Path] = []
    for folder in candidates:
        if folder.is_dir():
            found.extend(folder.glob("*.so"))

    # Collect every native dependency for this ABI, not just the main module.
    # Some SDK revisions place transitive Prefab dependencies in sibling modules.
    # Including only libdiscord_partner_sdk.so can otherwise leave DT_NEEDED
    # libraries missing at runtime. The ABI filter prevents cross-ABI mixing.
    for path in sdk_root.rglob("*.so"):
        if abi in path.parts or f"android.{abi}" in path.as_posix():
            found.append(path)

    unique = {p.resolve() for p in found}
    return sorted(unique)


def main() -> None:
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--aar", required=True, type=Path, help="Discord discord_partner_sdk.aar downloaded from Developer Portal")
    parser.add_argument("--ndk", type=Path, default=Path(os.environ.get("ANDROID_NDK_HOME", os.environ.get("ANDROID_NDK_ROOT", ""))), help="Android NDK root (or ANDROID_NDK_HOME)")
    parser.add_argument("--abi", action="append", dest="abis", help="Target ABI; repeatable (default: arm64-v8a)")
    parser.add_argument("--reference-apk", type=Path, help="Optional base APK; require the NDK C++ runtime to match its existing libc++_shared.so byte-for-byte")
    parser.add_argument("--build-root", type=Path, default=ROOT / "build" / "discord-rpc")
    parser.add_argument("--cmake", default=shutil.which("cmake") or "cmake")
    args = parser.parse_args()

    aar = args.aar.expanduser().resolve()
    ndk = args.ndk.expanduser().resolve()
    if not aar.is_file(): fail(f"Discord AAR not found: {aar}")
    if not ndk.is_dir(): fail("Android NDK not found. Set ANDROID_NDK_HOME or pass --ndk.")
    toolchain = ndk / "build" / "cmake" / "android.toolchain.cmake"
    if not toolchain.is_file(): fail(f"NDK CMake toolchain missing: {toolchain}")

    abis = args.abis or list(DEFAULT_ABIS)
    build_root = args.build_root.expanduser().resolve()
    sdk_root = build_root / "sdk-aar"
    if sdk_root.exists(): shutil.rmtree(sdk_root)
    entries = safe_extract_aar(aar, sdk_root)
    if not any("discordpp.h" in item for item in entries):
        fail("discordpp.h was not found in the SDK AAR. Use the Discord Social SDK C++ Android AAR, not another package.")

    output_root = build_root / "native"
    if output_root.exists():
        shutil.rmtree(output_root)
    output_root.mkdir(parents=True, exist_ok=True)
    for abi in abis:
        sdk_libs = sdk_library_paths(sdk_root, abi)
        if not any(p.name == "libdiscord_partner_sdk.so" for p in sdk_libs):
            fail(f"The AAR does not include libdiscord_partner_sdk.so for {abi}. Available libraries: {[p.name for p in sdk_libs]}")

        build_dir = build_root / f"cmake-{abi}"
        configure = [
            args.cmake, "-S", str(ROOT / "native"), "-B", str(build_dir),
            f"-DCMAKE_TOOLCHAIN_FILE={toolchain}",
            f"-DANDROID_NDK={ndk}",
            f"-DANDROID_ABI={abi}",
            "-DANDROID_PLATFORM=android-24",
            "-DANDROID_STL=c++_shared",
            f"-DDISCORD_SDK_ROOT={sdk_root}",
            "-DCMAKE_BUILD_TYPE=Release",
        ]
        # Termux packages ship a native Ninja binary. Selecting it explicitly
        # avoids CMake probing desktop SDK build tools that cannot run on Bionic.
        ninja = shutil.which("ninja")
        if ninja:
            configure.extend(["-G", "Ninja", f"-DCMAKE_MAKE_PROGRAM={ninja}"])
        run(configure)
        run([args.cmake, "--build", str(build_dir), "--config", "Release", "--parallel"])

        candidates = list(build_dir.rglob("libbalatro_discord_rpc.so"))
        if not candidates:
            fail(f"CMake completed but libbalatro_discord_rpc.so was not produced for {abi}.")
        ndk_runtime = ndk_shared_cpp_runtime(ndk, abi)
        runtime_to_package = ndk_runtime.read_bytes()
        reference_apk = args.reference_apk.expanduser().resolve() if args.reference_apk else None

        if reference_apk:
            reference_runtime = reference_runtime_from_apk(reference_apk, abi)
            if abi == "arm64-v8a":
                if (len(reference_runtime) < 20
                        or reference_runtime[:4] != b"\x7fELF"
                        or reference_runtime[4] != 2
                        or reference_runtime[5] != 1
                        or int.from_bytes(reference_runtime[18:20], "little") != 183):
                    fail("Reference libc++_shared.so is not a valid AArch64 ELF library.")
            runtime_to_package = reference_runtime

        sdk_runtime = next((p for p in sdk_libs if p.name == "libc++_shared.so"), None)
        if sdk_runtime and sdk_runtime.read_bytes() != runtime_to_package:
            fail(f"Discord SDK C++ runtime conflicts with the selected base APK runtime for {abi}.")

        target_dir = output_root / abi
        target_dir.mkdir(parents=True, exist_ok=True)
        shutil.copy2(candidates[0], target_dir / "libbalatro_discord_rpc.so")

        for library in sdk_libs:
            if library.name != "libc++_shared.so":
                shutil.copy2(library, target_dir / library.name)

        (target_dir / "libc++_shared.so").write_bytes(runtime_to_package)
        print(f"Built Android native payload: {target_dir}")

    print("Done. Pass --native-root", output_root, "to tools/inject_apk.py when packaging the APK.")


if __name__ == "__main__":
    main()
