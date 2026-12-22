"""A stand-in for Balatro, made from the patches: the lines they expect to find, in place,
with filler between. The real pipeline runs on it (extract, patch, package), so build.py and
the Android launcher can be held to the same result without a copy of the game.
"""

import os
import sys
import zipfile

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
sys.path.insert(0, ROOT)
sys.path.insert(0, os.path.join(ROOT, "tools"))
import build  # noqa: E402
import patches  # noqa: E402

PNG = b"\x89PNG\r\n\x1a\n not a picture \r\n"


def _vanilla(hunks, extra=""):
    lines = []
    for hunk in hunks:
        old = [text for tag, text in hunk["lines"] if tag != b"+"]
        while len(lines) < hunk["start"] - 1:
            lines.append(b"-- line %d\n" % (len(lines) + 1))
        lines += old
    return b"".join(lines) + extra.encode("utf-8")


def files(target):
    """The code and a few resources, by path."""
    game = {}
    for name, path in patches._patch_files(target):
        with open(path, "rb") as f:
            game[name] = _vanilla(patches.parse_patch(f.read(), name))
    version = b"1.0.1o-FULL\n1.0.1o\nPROD_PC_Console" if target == "steam" else game["version.jkr"]
    game["version.jkr"] = version
    for name, pairs in build.READABLETRO_LUA_PATCHES.items():
        missing = [old for old, _ in pairs if old.encode() not in game[name]]
        game[name] += "".join(f"-- {old}\n" for old in missing).encode()
    if build.CRT_PATCH_ORIGINAL.encode() not in game["game.lua"]:
        game["game.lua"] += b"-- " + build.CRT_PATCH_ORIGINAL.encode() + b"\n"
    game["challenges.lua"] = "-- кирилица и 日本語\nreturn {}\n".encode()
    noise = build.CRT_NOISE_COMMENTED_LINES if target == "mobile" else build.CRT_NOISE_LIVE_LINES
    game["resources/shaders/CRT.fs"] = (build.CRT_MASK_ORIGINAL + "\n" + "\n".join(old for old, _ in noise) + "\n").encode()
    game["resources/shaders/flame.fs"] = (build.FLAME_PRECISION_ANCHOR + build.FLAME_EFFECT_ORIGINAL + "\n{}\n").encode()
    game["resources/shaders/background.fs"] = b"// the game's\n"
    game["resources/shaders/splash.fs"] = b"// the game's\n"
    # Readabletro stands in for these; the real game has every one of them.
    for name in os.listdir(os.path.join(ROOT, "patches", "readabletro", "textures", "2x")):
        game["resources/textures/2x/" + name] = PNG
    game["resources/textures/1x/Jokers.png"] = PNG
    game["resources/sounds/card1.ogg"] = os.urandom(5000)
    game["resources/fonts/m6x11plus.ttf"] = b"font\r\n"
    game["localization/en-us.lua"] = b"return {}\n"
    game["localization/de.lua"] = "return {k = 'Grüße'}\n".encode()
    if target == "mobile":
        # Google Play's text files have CRLF, and two files the patched game leaves out.
        for name in patches.MOBILE_ONLY:
            game[name] = b"-- mobile only\n"
        for name in game:
            if name.endswith((".lua", ".fs", ".jkr")):
                game[name] = game[name].replace(b"\n", b"\r\n")
    return game


def write(path, target, prefix="", front=b"", more=None):
    """A zip with the game under `prefix`, after `front` (Steam's exe is LÖVE, then the zip)."""
    with open(path, "wb") as f:
        f.write(front)
    # A plain zip put behind the program, so its offsets count from the zip's own start.
    inner = path + ".zip"
    with zipfile.ZipFile(inner, "w", zipfile.ZIP_DEFLATED) as z:
        for name, data in files(target).items():
            z.writestr(prefix + name, data)
        for name, data in (more or {}).items():
            z.writestr(name, data)
    with open(inner, "rb") as f, open(path, "ab") as out:
        out.write(f.read())
    os.remove(inner)

