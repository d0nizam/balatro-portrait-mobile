#!/usr/bin/env python3
"""Copy the patch's source files into a local balatro-portrait-mobile checkout."""
from __future__ import annotations
import argparse
import shutil
import sys
from pathlib import Path

sys.path.insert(0, str(Path(__file__).resolve().parent))
from patch_build import patch_build_file

ROOT = Path(__file__).resolve().parents[1]


def copy_tree(source: Path, destination: Path) -> None:
    if not source.exists() or source.resolve() == destination.resolve():
        return
    shutil.copytree(source, destination, dirs_exist_ok=True, ignore=shutil.ignore_patterns("__pycache__", "*.pyc", ".pytest_cache"))


def mod_source() -> Path | None:
    """The bundled mod lives in this repository under src/install_mods; older
    patch archives kept a copy as discord-rpc/mod."""
    for candidate in (ROOT.parent / "src" / "install_mods" / "BalatroDiscordRPC", ROOT / "mod"):
        if (candidate / "main.lua").is_file():
            return candidate
    return None


def main() -> None:
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("repo", type=Path, help="Path to your local balatro-portrait-mobile fork")
    args = parser.parse_args()
    repo = args.repo.expanduser().resolve()
    if not (repo / "build.py").is_file() or not (repo / "src").is_dir():
        raise SystemExit("ERROR: this does not look like a balatro-portrait-mobile checkout (build.py and src/ are required).")

    bundled_mod = mod_source()
    if bundled_mod is None:
        raise SystemExit("ERROR: BalatroDiscordRPC mod sources were not found next to discord-rpc/.")
    copy_tree(bundled_mod, repo / "src" / "install_mods" / "BalatroDiscordRPC")
    copy_tree(ROOT / "native", repo / "discord-rpc" / "native")
    copy_tree(ROOT / "android", repo / "discord-rpc" / "android")
    copy_tree(ROOT / "tools", repo / "discord-rpc" / "tools")
    copy_tree(ROOT / "docs", repo / "discord-rpc" / "docs")
    copy_tree(ROOT / "tests", repo / "discord-rpc" / "tests")
    for name in ("README.md", "README_BG.md", "PR_DESCRIPTION_BG.md", "THIRD_PARTY_NOTICES.md", "CHANGELOG_BG.md", "PATCH_CONTENTS.md", ".gitignore"):
        destination = repo / "discord-rpc" / name
        if destination.parent.is_dir() and (ROOT / name).resolve() != destination.resolve():
            shutil.copy2(ROOT / name, destination)

    # Wire the Discord APK injector into the actual upstream signing function.
    # The patcher validates the expected upstream symbols and creates a pristine backup.
    patch_build_file(repo / "build.py", backup=True)

    root_gitignore = repo / ".gitignore"
    ignore_block = (
        "# BEGIN Balatro Discord RPC local build files\n"
        "/build.py.balatro-discord-rpc.bak\n"
        "/discord-rpc/vendor/\n"
        "/discord-rpc/build/\n"
        "# END Balatro Discord RPC local build files\n"
    )
    existing_ignore = root_gitignore.read_text(encoding="utf-8") if root_gitignore.is_file() else ""
    updated_ignore = existing_ignore
    if "!/src/install_mods/" not in updated_ignore and (repo / "src" / "install_mods").is_dir():
        marker = "!/src/smali/\n"
        addition = "# The bundled Discord Rich Presence mod is our own source, not game code.\n!/src/install_mods/\n"
        if marker in updated_ignore:
            updated_ignore = updated_ignore.replace(marker, marker + addition, 1)
        else:
            separator = "\n" if updated_ignore and not updated_ignore.endswith("\n") else ""
            updated_ignore = updated_ignore + separator + addition
    if "# BEGIN Balatro Discord RPC local build files" not in updated_ignore:
        separator = "\n" if updated_ignore and not updated_ignore.endswith("\n") else ""
        updated_ignore = updated_ignore + separator + ignore_block
    if updated_ignore != existing_ignore:
        root_gitignore.write_text(updated_ignore, encoding="utf-8")

    print("Installed source files into:")
    print("  mod:       src/install_mods/BalatroDiscordRPC")
    print("  integration support: discord-rpc/")
    print("  build pipeline:      build.py (hook before _sign_apk)")
    print("  Termux one-command:  bash discord-rpc/tools/termux-build.sh --sdk <DiscordSocialSdk.zip> --reference-apk <base.apk>")
    print("Next read: discord-rpc/README_BG.md")
    print("PR template: discord-rpc/PR_DESCRIPTION_BG.md")
    print("The proprietary Discord SDK AAR and built .so files are intentionally not copied or committed.")


if __name__ == "__main__":
    main()
