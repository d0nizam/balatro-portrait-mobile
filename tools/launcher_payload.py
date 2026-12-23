#!/usr/bin/env python3
"""What the Android launcher carries instead of the game (assets/portrait in its APK).

    python tools/launcher_payload.py OUT [--no-steamodded]

The launcher (android/java, PortraitInstaller) puts the portrait game together on the
phone from the player's own copy. It needs what build.py has here, in a form that Java
reads without a parser: the patches, our own Lua, Readabletro, and the find/replace rules
build.py runs on the game's Lua and shaders. None of it is the game.

    version.txt      a hash of everything below, then the mod's version
    tested.txt       the game versions the patches are made for
    patches/<set>/   index.txt and the patches, for Steam's copy and for Google Play's
    files.txt        option, name in the game, name here
    rules.txt        option, name in the game, first|guarded|all, number of rules/<n>.find
                     and .put. "first" and "guarded" skip a file that has the change already
    steamodded.zip   the Steamodded release, and steamodded.txt with its version

Options: "-" always, "readabletro" when chosen, "nocrt" when the CRT effect is off.
"""

import argparse
import hashlib
import os
import shutil
import sys
import zipfile

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
sys.path.insert(0, ROOT)
sys.path.insert(0, os.path.join(ROOT, "tools"))
import build  # noqa: E402
import patches  # noqa: E402

CRT = "resources/shaders/CRT.fs"
FLAME = "resources/shaders/flame.fs"


def rules():
    """The edits of build.py's _apply_* steps, in their order."""
    found = [("nocrt", "game.lua", "guarded", build.CRT_PATCH_ORIGINAL, build.CRT_PATCH_MODIFIED),
             ("-", CRT, "guarded", build.CRT_MASK_ORIGINAL, build.CRT_MASK_MODIFIED)]
    for old, new in build.CRT_NOISE_COMMENTED_LINES + build.CRT_NOISE_LIVE_LINES:
        found.append(("-", CRT, "all", old, new))
    found.append(("-", FLAME, "first", build.FLAME_PRECISION_ANCHOR, build.FLAME_PRECISION_PATCHED))
    found.append(("-", FLAME, "first", build.FLAME_EFFECT_ORIGINAL, build.FLAME_EFFECT_PATCHED))
    for name, pairs in build.READABLETRO_LUA_PATCHES.items():
        for old, new in pairs:
            found.append(("readabletro", name, "all", old, new))
    return found


def _read(path):
    with open(path, "rb") as f:
        return f.read()


def collect(steamodded=None):
    """{name under assets/portrait: bytes}. `steamodded` is (version, {path: bytes})."""
    out = {"tested.txt": "\n".join(patches.TESTED_VERSIONS).encode()}

    for target in patches.PATCH_DIRS:
        index = []
        for name, path in patches._patch_files(target):
            index.append(name)
            out[f"patches/{target}/{name}.patch"] = _read(path).replace(b"\r\n", b"\n")
        out[f"patches/{target}/index.txt"] = "\n".join(index).encode()

    files = []
    src = os.path.join(ROOT, "src")
    for name in sorted(os.listdir(src)):
        if name.startswith("portrait_") and name.endswith(".lua"):
            files.append(("-", name, "own/" + name, _read(os.path.join(src, name)).replace(b"\r\n", b"\n")))
    extra = os.path.join(ROOT, "patches", "readabletro")
    for folder in ("fonts", "shaders", "textures/2x"):
        for name in sorted(os.listdir(os.path.join(extra, folder))):
            path = f"{folder}/{name}"
            files.append(("readabletro", "resources/" + path, "readabletro/" + path, _read(os.path.join(extra, path))))
    for _, _, name, data in files:
        out[name] = data
    out["files.txt"] = "\n".join("\t".join(entry[:3]) for entry in files).encode()

    lines = []
    for number, (option, name, how, old, new) in enumerate(rules()):
        out[f"rules/{number}.find"] = old.encode("utf-8")
        out[f"rules/{number}.put"] = new.encode("utf-8")
        lines.append(f"{option}\t{name}\t{how}\t{number}")
    out["rules.txt"] = "\n".join(lines).encode()

    out["dexer.jar"] = _read(os.path.join(ROOT, "android", "dexer.jar"))

    digest = hashlib.sha256()
    if steamodded:
        version, mod = steamodded
        out["steamodded.txt"] = version.encode()
        for name in sorted(mod):
            digest.update(name.encode() + b"\0" + hashlib.sha256(mod[name]).digest())
    for name in sorted(out):
        digest.update(name.encode() + b"\0" + hashlib.sha256(out[name]).digest())
    out["version.txt"] = f"{digest.hexdigest()}\n{build.MOD_VERSION}".encode()
    return out


def write(folder, steamodded=None):
    if os.path.isdir(folder):
        shutil.rmtree(folder)
    for name, data in collect(steamodded).items():
        path = os.path.join(folder, name.replace("/", os.sep))
        os.makedirs(os.path.dirname(path), exist_ok=True)
        with open(path, "wb") as f:
            f.write(data)
    if steamodded:
        with zipfile.ZipFile(os.path.join(folder, "steamodded.zip"), "w", zipfile.ZIP_DEFLATED) as z:
            for name in sorted(steamodded[1]):
                z.writestr(name, steamodded[1][name])


def main():
    parser = argparse.ArgumentParser(description="Write the Android launcher's payload to a folder.")
    parser.add_argument("out")
    parser.add_argument("--no-steamodded", action="store_true")
    args = parser.parse_args()
    mod = None if args.no_steamodded else (build.STEAMODDED_TESTED, build._fetch_steamodded(build.STEAMODDED_TESTED))
    write(args.out, mod)
    print(f"  Launcher payload -> {args.out}")


if __name__ == "__main__":
    main()
