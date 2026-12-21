#!/usr/bin/env python3
"""Stage Discord's official Android AAR from a local file/folder or private URL.

Inputs can be the official Discord SDK ZIP, an extracted SDK folder, a bare
discord_partner_sdk.aar, or an HTTPS URL of a private artifact (token from the
BALATRO_DISCORD_SDK_TOKEN environment variable). The script finds, validates,
hashes and copies the AAR into a gitignored vendor directory so subsequent
builds are repeatable. It never bundles or commits the proprietary SDK.
"""
from __future__ import annotations

import argparse
import hashlib
import io
import json
import os
import sys
import tempfile
import urllib.error
import urllib.parse
import urllib.request
import zipfile
from pathlib import Path, PurePosixPath

DEFAULT_DEST = Path(__file__).resolve().parents[1] / "vendor" / "discord_partner_sdk.aar"
AAR_SUFFIX = "discord_social_sdk/lib/release/discord_partner_sdk.aar"
REQUIRED_PREFIX = "prefab/modules/discord_partner_sdk/"
SDK_TOKEN_ENV = "BALATRO_DISCORD_SDK_TOKEN"
DOWNLOAD_LIMIT_BYTES = 512 * 1024 * 1024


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


def _is_allowed_url(url: str) -> bool:
    parts = urllib.parse.urlsplit(url)
    if parts.scheme == "https":
        return True
    return parts.scheme == "http" and parts.hostname in ("127.0.0.1", "localhost", "::1")


def _safe_url_label(url: str) -> str:
    parts = urllib.parse.urlsplit(url)
    host = parts.hostname or "unknown"
    name = PurePosixPath(parts.path).name or "sdk"
    return f"{host}/{name}"


class _SafeRedirectHandler(urllib.request.HTTPRedirectHandler):
    """Strip the bearer token when GitHub redirects to a signed asset host."""

    def redirect_request(self, req, fp, code, msg, headers, newurl):
        if not _is_allowed_url(newurl):
            fail(f"Refusing redirect to unsupported SDK URL: {_safe_url_label(newurl)}")
        new = super().redirect_request(req, fp, code, msg, headers, newurl)
        if new is not None:
            old = urllib.parse.urlsplit(req.full_url)
            target = urllib.parse.urlsplit(new.full_url)
            if (old.scheme, old.netloc) != (target.scheme, target.netloc):
                new.remove_header("Authorization")
        return new


def download_sdk(url: str, token: str | None, destination_dir: Path) -> tuple[Path, str]:
    """Fetch a private SDK artifact (ZIP or AAR) to a temporary file."""
    if not _is_allowed_url(url):
        fail("SDK URL must use https:// (http:// is accepted only for loopback testing).")
    parts = urllib.parse.urlsplit(url)
    if parts.username or parts.password:
        fail("Do not put credentials in the SDK URL; use the BALATRO_DISCORD_SDK_TOKEN environment variable.")
    label = _safe_url_label(url)
    headers = {
        "User-Agent": "balatro-portrait-mobile-discord-rpc-sdk-fetch",
        # GitHub's release-asset API only returns the binary when the Accept
        # header is exactly application/octet-stream; adding */* gets JSON.
        "Accept": "application/octet-stream",
    }
    if token:
        headers["Authorization"] = f"Bearer {token}"
    opener = urllib.request.build_opener(_SafeRedirectHandler())
    print(f"Downloading Discord SDK artifact from {label} ...")
    temp_path = None
    try:
        with opener.open(urllib.request.Request(url, headers=headers), timeout=180) as response:
            declared = response.headers.get("Content-Length")
            if declared and declared.isdigit() and int(declared) > DOWNLOAD_LIMIT_BYTES:
                fail("SDK artifact is unexpectedly large (>512 MB).")
            with tempfile.NamedTemporaryFile(
                prefix="balatro-discord-sdk-", suffix=".download", dir=str(destination_dir), delete=False
            ) as output:
                temp_path = Path(output.name)
                total = 0
                while True:
                    chunk = response.read(1024 * 1024)
                    if not chunk:
                        break
                    total += len(chunk)
                    if total > DOWNLOAD_LIMIT_BYTES:
                        fail("Downloaded SDK artifact is unexpectedly large (>512 MB).")
                    output.write(chunk)
    except urllib.error.HTTPError as exc:
        if temp_path is not None:
            temp_path.unlink(missing_ok=True)
        fail(
            f"Could not download SDK artifact ({label}): HTTP {exc.code}. "
            f"Check the URL/access and {SDK_TOKEN_ENV}."
        )
    except urllib.error.URLError as exc:
        if temp_path is not None:
            temp_path.unlink(missing_ok=True)
        fail(f"Could not download SDK artifact ({label}): {exc.reason}")
    except BaseException:
        if temp_path is not None:
            temp_path.unlink(missing_ok=True)
        raise
    if temp_path is None:
        fail(f"Could not download SDK artifact ({label}).")
    return temp_path, label


def inspect_aar(data: bytes) -> tuple[list[str], list[str]]:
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


def _looks_like_aar(names: set[str]) -> bool:
    return "AndroidManifest.xml" in names and any(name.startswith(REQUIRED_PREFIX) for name in names)


def find_single_aar(source: Path, label: str | None = None) -> tuple[bytes, str]:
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
        fail(f"SDK ZIP/folder/AAR not found: {source}")

    try:
        with zipfile.ZipFile(source) as archive:
            names = set(archive.namelist())
            if _looks_like_aar(names):
                return source.read_bytes(), label or source.name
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
    parser.add_argument("sdk_source", nargs="?", type=Path, help="Discord Social SDK ZIP, extracted SDK folder, or discord_partner_sdk.aar")
    parser.add_argument("--url", help=f"HTTPS URL of a private SDK artifact (ZIP or AAR). Bearer token is read from {SDK_TOKEN_ENV}.")
    parser.add_argument("--output", type=Path, default=DEFAULT_DEST, help=f"AAR output path (default: {DEFAULT_DEST})")
    parser.add_argument("--expected-sha256", help="Optional expected SHA-256 of the staged Discord AAR for reproducible/pinned staging")
    parser.add_argument("--force", action="store_true", help="Replace an already staged AAR")
    args = parser.parse_args()

    if bool(args.sdk_source) == bool(args.url):
        parser.error("provide exactly one of: sdk_source (ZIP/folder/AAR) or --url URL")
    output = args.output.expanduser().resolve()
    output.parent.mkdir(parents=True, exist_ok=True)
    temp_path = None
    source_label = None
    if args.url:
        token = os.environ.get(SDK_TOKEN_ENV, "").strip() or None
        temp_path, source_label = download_sdk(args.url.strip(), token, output.parent)
        sdk_source = temp_path
    else:
        sdk_source = args.sdk_source.expanduser().resolve()
    try:
        data, source_member = find_single_aar(sdk_source, label=source_label)
    finally:
        if temp_path is not None:
            temp_path.unlink(missing_ok=True)
    abis, headers = inspect_aar(data)
    incoming_hash = hashlib.sha256(data).hexdigest()
    if args.expected_sha256 and incoming_hash.lower() != args.expected_sha256.strip().lower():
        fail(f"SHA-256 mismatch: expected {args.expected_sha256}, got {incoming_hash}")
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
        "source": source_label or sdk_source.name,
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
