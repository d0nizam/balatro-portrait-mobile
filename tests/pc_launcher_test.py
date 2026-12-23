"""The PC launcher without its window: what it hands to build.py, and what it packs.

    python tests/pc_launcher_test.py
"""

import os
import sys

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
sys.path.insert(0, ROOT)
sys.path.insert(0, os.path.join(ROOT, "tools"))
import build  # noqa: E402
import launcher  # noqa: E402
import pack_launcher  # noqa: E402


def check(name, got, want):
    if got != want:
        sys.exit(f"FAIL {name}: {got!r} != {want!r}")
    print(f"ok   {name}")


def flags(**settings):
    """What build.py makes of the launcher's command."""
    parts = launcher.command({"game": "Balatro.exe", "readabletro": True, "crt": True, "steamodded": False, **settings})
    sys.argv = parts[1:]
    return build._parse_args()


plain = flags()
# build.py asks about whatever is left open, and nobody is there to answer.
check("nothing is left to ask", [plain[key] for key in ("crt", "readabletro", "ios")], [False, True, False])
check("Discord is in it", plain.get("discord", True), True)
check("the game", plain["balatro_path"], "Balatro.exe")
check("no mods unless chosen", plain.get("steamodded"), None)
other = flags(readabletro=False, crt=False, steamodded=True, save="takeout.zip")
check("the other choices", [other[key] for key in ("crt", "readabletro", "import_save")], [True, False, "takeout.zip"])
check("Steamodded is the tested release", other["steamodded"], "tested")
check("both languages have every text", [k for k, v in launcher.TEXT.items() if len(v) != 2 or not all(v)], [])

names = pack_launcher.tracked()
for needed in ("build.py", "tools/patches.py", "patches/portrait/game.lua.patch", "src/portrait_config.lua",
               "src/smali/org/love2d/android/PortraitStorageGate.smali", "android/res/xml/balatro_backup_rules.xml"):
    check(f"packed: {needed}", needed in names, True)
modules = pack_launcher.imports(names)
check("packed: the modules build.py uses", [m for m in ("zipfile", "urllib.request", "plistlib", "tarfile") if m not in modules], [])
print("all passed")
