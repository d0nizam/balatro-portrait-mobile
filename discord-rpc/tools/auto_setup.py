#!/usr/bin/env python3
"""One-step Discord RPC native setup for the automatic yes/no build option.

Loads optional local configuration files (~/.discord-sdk-env and
discord-rpc/sdk.env, both outside version control), discovers a local or
private SDK source and a reference APK, then runs prepare_discord.py.

The user does not need to pass flags for this: build.py and termux-build.sh ask
only whether Discord Rich Presence is wanted and call this script automatically.
"""
from __future__ import annotations

import argparse
import os
import subprocess
import sys
import urllib.request
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]
REPO_ROOT = ROOT.parent
PREPARE = ROOT / "tools" / "prepare_discord.py"
DEFAULT_STAGED_AAR = ROOT / "vendor" / "discord_partner_sdk.aar"
DEFAULT_STAGED_METADATA = ROOT / "vendor" / "discord_sdk_info.json"
LOVELY_BASE_URL = "https://lmm.shorty.systems/base.apk"
SDK_PORTAL_URL = "https://discord.com/developers/applications/select/social-sdk/downloads"

ENV_KEYS = (
    "BALATRO_DISCORD_SDK_URL",
    "BALATRO_DISCORD_SDK_TOKEN",
    "BALATRO_DISCORD_SDK_SHA256",
    "BALATRO_DISCORD_SDK_ZIP",
    "BALATRO_DISCORD_REFERENCE_APK",
)
DOWNLOAD_DIRS = (
    Path.home() / "storage" / "downloads",
    Path.home() / "Downloads",
    Path.home() / "Download",
)
SDK_PATTERNS = (
    "DiscordSocialSdk*.zip",
    "DiscordSocialSdk*.aar",
    "discord_social_sdk*.zip",
    "discord_partner_sdk*.aar",
)


def fail(message: str) -> "NoReturn":
    raise SystemExit(f"ERROR: {message}")


def env_files() -> tuple[Path, ...]:
    downloads = Path.home() / "storage" / "downloads"
    return (
        Path.home() / ".discord-sdk-env",
        ROOT / "sdk.env",
        REPO_ROOT / "discord-sdk.env",
        REPO_ROOT / ".discord-sdk-env",
        downloads / "discord-sdk.env",
        downloads / ".discord-sdk-env",
    )


def load_local_env() -> list[str]:
    """Load recognized keys from local env files; explicit env variables win."""
    loaded: list[str] = []
    for path in env_files():
        if not path.is_file():
            continue
        try:
            lines = path.read_text(encoding="utf-8").splitlines()
        except OSError:
            continue
        for raw in lines:
            line = raw.strip()
            if not line or line.startswith("#"):
                continue
            if line.startswith("export "):
                line = line[len("export "):].strip()
            if "=" not in line:
                continue
            key, value = line.split("=", 1)
            key, value = key.strip(), value.strip()
            if key not in ENV_KEYS:
                continue
            if len(value) >= 2 and value[0] == value[-1] and value[0] in ("'", '"'):
                value = value[1:-1]
            # An explicit environment variable (or earlier file) takes precedence.
            if key not in os.environ:
                os.environ[key] = value
        loaded.append(str(path))
    return loaded


def _download_dirs() -> tuple[Path, ...]:
    dirs = list(DOWNLOAD_DIRS)
    extra = os.environ.get("BALATRO_DISCORD_DOWNLOAD_DIR", "").strip()
    if extra:
        dirs.insert(0, Path(extra).expanduser())
    return tuple(dirs)


def find_local_sdk() -> Path | None:
    explicit = os.environ.get("BALATRO_DISCORD_SDK_ZIP", "").strip()
    if explicit:
        path = Path(explicit).expanduser()
        if not path.exists():
            fail(f"BALATRO_DISCORD_SDK_ZIP points to a missing file/folder: {path}")
        return path
    for folder in _download_dirs():
        if not folder.is_dir():
            continue
        for pattern in SDK_PATTERNS:
            matches = [p for p in folder.glob(pattern) if p.is_file()]
            if matches:
                return max(matches, key=lambda p: p.stat().st_mtime)
    return None


def find_reference_apk(explicit: Path | None = None) -> tuple[Path, bool]:
    """Return (reference_apk, downloaded). Downloads the upstream base APK only
    when no local Balatro Portrait Mobile APK is available."""
    if explicit is not None:
        path = explicit.expanduser()
        if not path.is_file():
            fail(f"Reference APK not found: {path}")
        return path.resolve(), False
    raw = os.environ.get("BALATRO_DISCORD_REFERENCE_APK", "").strip()
    if raw:
        path = Path(raw).expanduser()
        if not path.is_file():
            fail(f"BALATRO_DISCORD_REFERENCE_APK points to a missing APK: {path}")
        return path.resolve(), False
    candidates: list[Path] = []
    for folder in _download_dirs():
        candidates.extend([folder / "balatro-portrait-mobile.apk", folder / "Balatro Portrait Mobile.apk"])
    candidates.extend([
        REPO_ROOT / "balatro-mobile-maker" / "lovely-base.apk",
        REPO_ROOT / "balatro-mobile-maker" / "balatro-aligned-debugSigned.apk",
        REPO_ROOT / "balatro-mobile-maker" / "balatro.apk",
        REPO_ROOT / "balatro-portrait-mobile.apk",
    ])
    for candidate in candidates:
        if candidate.is_file():
            return candidate.resolve(), False

    dest = REPO_ROOT / "balatro-mobile-maker" / "lovely-base.apk"
    dest.parent.mkdir(parents=True, exist_ok=True)
    print(f"Downloading reference LÖVE base APK from {LOVELY_BASE_URL} ...")
    tmp = dest.with_name(dest.name + ".part")
    try:
        request = urllib.request.Request(LOVELY_BASE_URL, headers={"User-Agent": "Mozilla/5.0"})
        with urllib.request.urlopen(request, timeout=180) as response, open(tmp, "wb") as output:
            while True:
                chunk = response.read(1024 * 1024)
                if not chunk:
                    break
                output.write(chunk)
        tmp.replace(dest)
    except Exception as exc:
        tmp.unlink(missing_ok=True)
        fail(
            "Could not download a reference APK for the libc++ runtime check "
            f"({exc}). Set BALATRO_DISCORD_REFERENCE_APK to a Balatro Portrait Mobile APK."
        )
    return dest.resolve(), True


def build_command(args: argparse.Namespace) -> list[str]:
    command = [sys.executable, str(PREPARE)]
    if args.termux:
        command.append("--termux")
        command.extend(["--sdk-root", os.environ.get("ANDROID_HOME", str(Path.home() / "android-sdk"))])

    # Desktop and Termux builds both package the same LÖVE base APK, so both
    # need its exact libc++_shared.so for the native bridge runtime match.
    if args.reference_apk is not None:
        reference, _ = find_reference_apk(args.reference_apk)
        command.extend(["--reference-apk", str(reference)])
    else:
        reference, downloaded = find_reference_apk()
        command.extend(["--reference-apk", str(reference)])
        if downloaded:
            print(f"Using downloaded reference APK: {reference}")

    sdk_zip = find_local_sdk()
    sdk_url = os.environ.get("BALATRO_DISCORD_SDK_URL", "").strip()
    explicit_zip = os.environ.get("BALATRO_DISCORD_SDK_ZIP", "").strip()
    if explicit_zip:
        command.extend(["--sdk", str(sdk_zip)])
    elif sdk_url:
        command.extend(["--sdk-url", sdk_url])
    elif sdk_zip is not None:
        command.extend(["--sdk", str(sdk_zip)])
    elif DEFAULT_STAGED_AAR.is_file() and DEFAULT_STAGED_METADATA.is_file():
        print(f"Using previously staged Discord SDK AAR: {DEFAULT_STAGED_AAR}")
    else:
        fail(
            "Discord Rich Presence needs the official Discord Social SDK, but no SDK source was found.\n"
            f"  1. Download it once from Discord Developer Portal: {SDK_PORTAL_URL}\n"
            "     and put DiscordSocialSdk*.zip (or discord_partner_sdk.aar) in ~/storage/downloads/.\n"
            "  2. Or configure a private artifact in ~/.discord-sdk-env with\n"
            "     BALATRO_DISCORD_SDK_URL, BALATRO_DISCORD_SDK_TOKEN and BALATRO_DISCORD_SDK_SHA256.\n"
            "  3. Or rebuild and answer 'n' to Discord Rich Presence."
        )

    sha = os.environ.get("BALATRO_DISCORD_SDK_SHA256", "").strip()
    if sha:
        command.extend(["--expected-sha256", sha])
    return command


def main() -> int:
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--termux", action="store_true", help="Use the Termux ARM64 setup (NDK r25c, Termux packages).")
    parser.add_argument("--reference-apk", type=Path, help="Reference Balatro Portrait Mobile APK for the libc++ runtime check.")
    args = parser.parse_args()
    loaded = load_local_env()
    if loaded:
        print("Loaded local Discord SDK configuration:", ", ".join(loaded))
    command = build_command(args)
    print("Preparing Discord RPC native dependencies ...")
    # Do not echo the command: a private URL may contain a sensitive path.
    result = subprocess.run(command)
    return result.returncode


if __name__ == "__main__":
    raise SystemExit(main())
