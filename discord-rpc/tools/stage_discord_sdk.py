#!/usr/bin/env python3
"""Stage Discord's official Android AAR from a downloaded ZIP or extracted folder.

The script does not bypass Discord Developer Portal access or fetch proprietary
SDK files. After the one-time download, it finds, validates, hashes and copies the
AAR into a gitignored vendor directory so subsequent builds are repeatable.
"""
from __future__ import annotations

import argparse
import hashlib
import json
import shutil
import sys
import zipfile
from pathlib import Path, PurePosixPath

DEFAULT_DEST = Path(__file__).resolve().parents[1] / "vendor" / "discord_partner_sdk.aar"
AAR_SUFFIX = "discord_social_sdk/lib/release/discord_partner_sdk.aar"
REQUIRED_PREFIX = "prefab/modules/discord_partner_sdk/"


def fail(message: str) -> "NoReturn":
    raise SystemExit(f"ERROR: {message}")


def sha256_file(path: Path) -> str:
    digest = hashlib.sha256()
    with path.open("rb") as stream:
        for chunk in iter(lambda: stream.read(1024 * 1024), b""):
            digest.update(chunk)
    return digest.hexdigest()


def safe_member_name(name: str) -> bool:
    path = PurePosixPath(name)
    return not path.is_absolute() and ".." not in path.parts


def inspect_aar(data: bytes) -> tuple[list[str], list[str]]:
    import io

    try:
        archive = zipfile.ZipFile(io.BytesIO(data))
    except zipfile.BadZipFile:
        fail("The located discord_partner_sdk.aar is not a valid ZIP/AAR file.")

    names = set(archive.namelist())
    header_candidates = sorted(
        name for name in names
        if name.endswith("/discordpp.h") and name.startswith(REQUIRED_PREFIX)
    )
    if not header_candidates:
        fail("AAR is missing the Discord Social SDK Prefab header discordpp.h.")
    java_candidates = (
        "classes.jar",
        "libs/discord_partner_sdk.jar",
    )
    if not any(name in names for name in java_candidates):
        fail("AAR is missing the Discord Social SDK Java library.")

    abi_libraries = sorted(
        name.split("/libs/android.", 1)[1].split("/", 1)[0]
        for name in names
        if "/libs/android." in name
        and name.endswith("/libdiscord_partner_sdk.so")
    )
    if not abi_libraries:
        fail("AAR contains no Prefab libdiscord_partner_sdk.so ABI libraries.")
    return sorted(set(abi_libraries)), header_candidates


def find_single_aar(source: Path) -> tuple[bytes, str]:
    """Return AAR bytes and a stable source-relative member/path label."""
    if source.is_dir():
        candidates = sorted(path for path in source.rglob("discord_partner_sdk.aar") if path.is_file())
        if len(candidates) != 1:
            fail(
                "Expected exactly one discord_partner_sdk.aar in the extracted SDK folder; "
                f"found {len(candidates)}. Pass the folder containing discord_social_sdk/ or the SDK ZIP."
            )
        aar_path = candidates[0]
        return aar_path.read_bytes(), aar_path.relative_to(source).as_posix()

    if not source.is_file():
        fail(f"SDK ZIP/folder not found: {source}")

    try:
        with zipfile.ZipFile(source) as archive:
            candidates = [
                item for item in archive.infolist()
                if not item.is_dir() and item.filename.endswith(AAR_SUFFIX)
            ]
            if not candidates:
                # Allow harmless archive layout changes as long as the filename is unique.
                candidates = [
                    item for item in archive.infolist()
                    if not item.is_dir() and item.filename.rsplit("/", 1)[-1] == "discord_partner_sdk.aar"
                ]
            if len(candidates) != 1:
                fail(
                    "Expected exactly one discord_partner_sdk.aar in the SDK ZIP; "
                    f"found {len(candidates)}. Check the downloaded SDK package layout."
                )
            member = candidates[0]
            if not safe_member_name(member.filename):
                fail("Unsafe AAR path in SDK ZIP.")
            return archive.read(member), member.filename
    except zipfile.BadZipFile:
        fail("SDK download is not a valid ZIP archive.")


def main() -> int:
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("sdk_source", type=Path, help="Discord Social SDK ZIP or extracted SDK folder")
    parser.add_argument("--output", type=Path, default=DEFAULT_DEST, help=f"AAR output path (default: {DEFAULT_DEST})")
    parser.add_argument("--expected-sha256", help="Optional expected SHA-256 for reproducible/pinned SDK staging")
    parser.add_argument("--force", action="store_true", help="Replace an already staged AAR")
    args = parser.parse_args()

    sdk_source = args.sdk_source.expanduser().resolve()
    output = args.output.expanduser().resolve()
    data, source_member = find_single_aar(sdk_source)
    abis, headers = inspect_aar(data)
    incoming_hash = hashlib.sha256(data).hexdigest()
    if args.expected_sha256 and incoming_hash.lower() != args.expected_sha256.strip().lower():
        fail(f"SHA-256 mismatch: expected {args.expected_sha256}, got {incoming_hash}")
    output.parent.mkdir(parents=True, exist_ok=True)
    if output.exists() and not args.force:
        existing_hash = sha256_file(output)
        if existing_hash == incoming_hash:
            print(f"Already staged (same SHA-256): {output}")
            print("ABIs:", ", ".join(abis))
            return 0
        fail(f"AAR already exists and differs: {output} (use --force to replace it).")

    output.write_bytes(data)
    digest = sha256_file(output)
    metadata = {
        "source": sdk_source.name,
        "source_member": source_member,
        "aar": output.name,
        "sha256": digest,
        "android_abis": abis,
        "prefab_header_count": len(headers),
    }
    info_path = output.with_name("discord_sdk_info.json")
    info_path.write_text(json.dumps(metadata, indent=2) + "\n", encoding="utf-8")

    print(f"Staged Discord Social SDK Android AAR: {output}")
    print("SHA-256:", digest)
    print("ABIs:", ", ".join(abis))
    print("Metadata:", info_path)
    print("Next: run tools/build_native.py --aar", output)
    print("The AAR and metadata are in vendor/ and should remain gitignored.")
    return 0


if __name__ == "__main__":
    sys.exit(main())
