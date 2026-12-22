#!/usr/bin/env python3
"""Make balatro-discord-pack.zip, the Discord part for the Android launcher.

    python discord-rpc/tools/make_pack.py

The launcher works on the phone, where nothing can be compiled. This does it once, in
Termux or on a PC: it takes Discord's Android library the way the normal build does
(discord-sdk.env, or the file in Downloads), builds the bridge, turns the Java classes into
Android's format and packs the result. In the launcher choose the pack itself, or put it
in any release of the private repository your discord-sdk.env points to and choose
discord-sdk.env.

The pack holds Discord's own SDK: keep it private, like the SDK.
"""
from __future__ import annotations

import argparse
import json
import shutil
import subprocess
import sys
import tempfile
import zipfile
from pathlib import Path

TOOLS = Path(__file__).resolve().parent
ROOT = TOOLS.parent
sys.path.insert(0, str(TOOLS))

import auto_setup  # noqa: E402
import build_hook  # noqa: E402
import inject_apk  # noqa: E402
import termux_setup  # noqa: E402

NAME = "balatro-discord-pack.zip"
FORMAT = 1  # PortraitDiscord.FORMAT: a launcher takes only packs of its own format
ABI = "arm64-v8a"


def make(root: Path, output: Path) -> Path:
    """The pack, from what auto_setup.py has left in root/vendor and root/build."""
    sdk = build_hook.load_json(root / "vendor" / "discord_sdk_info.json")
    prepared = build_hook.load_json(root / "build" / "discord-rpc" / "prepare_manifest.json")
    android_jar, d8, native = build_hook.resolve_android_tools(root.parent, root, prepared)
    # The app has its own libc++_shared.so; the build has checked that it is the same one.
    libraries = [p for p in sorted((native / ABI).glob("*.so")) if p.name != "libc++_shared.so"]
    names = {p.name for p in libraries}
    if not {"libbalatro_discord_rpc.so", "libdiscord_partner_sdk.so"} <= names:
        build_hook.fail(f"native libraries for {ABI} are missing: {native / ABI}")

    output.parent.mkdir(parents=True, exist_ok=True)
    with tempfile.TemporaryDirectory(prefix="balatro-discord-pack-") as name:
        temp = Path(name)
        jar = temp / "discord.jar"
        dex = inject_apk.compile_bootstrap(
            ROOT / "android" / "DiscordRpcBootstrap.java", root / "vendor" / "discord_partner_sdk.aar", android_jar, d8, temp)
        with zipfile.ZipFile(jar, "w", zipfile.ZIP_DEFLATED) as z:
            for path in dex:
                z.write(path, path.name)
        with zipfile.ZipFile(output, "w", zipfile.ZIP_DEFLATED) as z:
            z.writestr("pack.json", json.dumps({"format": FORMAT, "aar_sha256": sdk["sha256"].lower(), "abi": ABI}) + "\n")
            z.write(jar, jar.name)
            for path in libraries:
                z.write(path, path.name)
    return output


def main() -> int:
    parser = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    parser.parse_args()
    setup = [sys.executable, str(TOOLS / "auto_setup.py")] + (["--termux"] if termux_setup.is_termux() else [])
    if subprocess.run(setup).returncode:
        return 1
    pack = make(ROOT, ROOT / "build" / NAME)
    for folder in auto_setup._download_dirs():
        if folder.is_dir():
            pack = Path(shutil.copy(pack, folder / NAME))
            break
    print(f"\nDiscord pack: {pack}")
    print("In the launcher: hold the Balatro icon > Launcher > Discord > Choose a file.")
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
