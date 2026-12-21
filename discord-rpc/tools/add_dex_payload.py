#!/usr/bin/env python3
"""Add D8-generated SDK DEX files to an apktool-rebuilt APK before signing.

apktool assembles smali directories, but does not reliably include arbitrary
classes*.dex files placed in its decoded project root. This post-build step
adds DEX files directly to the APK ZIP, preserving existing entries and storing
DEX uncompressed as required by Android's APK alignment conventions.
"""
from __future__ import annotations

import argparse
import os
import tempfile
import zipfile
from pathlib import Path


def fail(message: str) -> None:
    raise SystemExit(f"ERROR: {message}")


def next_classes_name(existing: set[str], index: int) -> str:
    while True:
        name = f"classes{index}.dex"
        if name not in existing:
            return name
        index += 1


def is_signature_entry(name: str) -> bool:
    upper = name.upper()
    if not upper.startswith("META-INF/"):
        return False
    leaf = upper.rsplit("/", 1)[-1]
    return leaf.endswith((".SF", ".RSA", ".DSA", ".EC")) or leaf.startswith("SIG-")


def add_dex(apk: Path, dex_dir: Path) -> list[str]:
    dex_files = sorted(dex_dir.glob("classes*.dex"), key=lambda p: (p.name != "classes.dex", p.name))
    if not dex_files:
        fail(f"No classes*.dex payloads found in {dex_dir}")

    fd, temp_name = tempfile.mkstemp(prefix=apk.stem + "-dex-", suffix=".apk", dir=str(apk.parent))
    os.close(fd)
    temp_apk = Path(temp_name)
    destinations: list[tuple[Path, str]] = []
    try:
        with zipfile.ZipFile(apk, "r") as source:
            infos = source.infolist()
            existing_names = {info.filename for info in infos}
            if "AndroidManifest.xml" not in existing_names:
                fail("Input file is not an APK: AndroidManifest.xml entry is missing")

            next_index = 2
            for dex in dex_files:
                destination_name = next_classes_name(existing_names, next_index)
                existing_names.add(destination_name)
                next_index = int(destination_name[len("classes"):-len(".dex")]) + 1
                destinations.append((dex, destination_name))

            with zipfile.ZipFile(temp_apk, "w") as output:
                for info in infos:
                    # ZIP rewriting invalidates any old v1 signature. Drop
                    # signature sidecars; the final APK must be re-signed.
                    if is_signature_entry(info.filename):
                        continue
                    # Reuse each ZipInfo and read by that object so the
                    # original compression method/metadata are retained.
                    # ZIP alignment is deliberately re-applied afterwards.
                    output.writestr(info, source.read(info))
                for dex, destination_name in destinations:
                    info = zipfile.ZipInfo(destination_name)
                    info.compress_type = zipfile.ZIP_STORED
                    info.external_attr = 0o100644 << 16
                    output.writestr(info, dex.read_bytes())
                    print(f"Added {dex.name} as {destination_name} ({dex.stat().st_size} bytes)")

        # Replace only after the input archive is closed (also works on Windows).
        temp_apk.replace(apk)
    except Exception:
        temp_apk.unlink(missing_ok=True)
        raise

    return [name for _, name in destinations]


def main() -> None:
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--apk", required=True, type=Path, help="Unsigned APK rebuilt by apktool")
    parser.add_argument("--dex-dir", required=True, type=Path, help="DEX payload directory produced by inject_apk.py")
    args = parser.parse_args()

    apk = args.apk.expanduser().resolve()
    dex_dir = args.dex_dir.expanduser().resolve()
    if not apk.is_file():
        fail(f"APK not found: {apk}")
    if not dex_dir.is_dir():
        fail(f"DEX payload directory not found: {dex_dir}")
    added = add_dex(apk, dex_dir)
    print("DEX payload added. Run zipalign, then sign the APK.")
    print("Added entries:", ", ".join(added))


if __name__ == "__main__":
    main()
