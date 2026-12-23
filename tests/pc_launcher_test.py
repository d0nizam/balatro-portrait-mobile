"""The PC launcher without its window: where it finds the game, what it hands to build.py,
and what it packs.

    python tests/pc_launcher_test.py
"""

import http.server
import os
import re
import sys
import tempfile
import threading

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
sys.path.insert(0, ROOT)
sys.path.insert(0, os.path.join(ROOT, "tools"))
sys.path.insert(0, os.path.join(ROOT, "tests"))
import build  # noqa: E402
import fake_game  # noqa: E402
import launcher  # noqa: E402
import pack_launcher  # noqa: E402
import patches  # noqa: E402


def check(name, got, want):
    if got != want:
        sys.exit(f"FAIL {name}: {got!r} != {want!r}")
    print(f"ok   {name}")


def flags(**settings):
    """What build.py makes of the launcher's command."""
    parts = launcher.command({"phone": "android", "game": "Balatro.exe", "readabletro": True, "crt": True, "steamodded": False, **settings})
    sys.argv = parts[1:]
    return build._parse_args()


plain = flags()
# build.py asks about whatever is left open, and nobody is there to answer.
check("nothing is left to ask", [plain[key] for key in ("crt", "readabletro", "ios")], [False, True, False])
check("Discord is in it", plain.get("discord", True), True)
check("the game", plain["balatro_path"], "Balatro.exe")
check("an APK for Android", plain.get("skip_apk", False), False)
iphone = flags(phone="iphone")
check("an IPA for an iPhone", (iphone["ios"], iphone["skip_apk"]), (True, True))
check("no mods unless chosen", plain.get("steamodded"), None)
other = flags(readabletro=False, crt=False, steamodded=True, save="takeout.zip")
check("the other choices", [other[key] for key in ("crt", "readabletro", "import_save")], [True, False, "takeout.zip"])
check("Steamodded is the tested release", other["steamodded"], "tested")

with tempfile.TemporaryDirectory() as home:
    os.environ["HOME"] = os.environ["USERPROFILE"] = home
    os.environ.pop("BALATRO_EXE", None)
    if os.name != "nt":  # there it is in the registry
        steam = os.path.join(home, ".local", "share", "Steam", "steamapps")
        library = os.path.join(home, "disk", "Games")
        exe = os.path.join(library, "steamapps", "common", "Balatro", "Balatro.exe")
        os.makedirs(steam)
        os.makedirs(os.path.dirname(exe))
        with open(os.path.join(steam, "libraryfolders.vdf"), "w") as f:
            f.write('"libraryfolders"\n{\n\t"0"\n\t{\n\t\t"path"\t\t"%s"\n\t}\n}\n' % library.replace("\\", "\\\\"))
        check("not in Steam", patches.find_balatro(), None)
        fake_game.write(exe, "steam", front=b"MZ LOVE")
        check("in a Steam library on another disk", launcher.find_game(), exe)
        os.remove(exe)
    # The launcher itself is in Downloads too, and its name begins the same.
    downloads = os.path.join(home, "Downloads")
    os.makedirs(os.path.join(downloads, "from Steam"))
    with open(os.path.join(downloads, "BalatroLauncher-windows.exe"), "wb") as f:
        f.write(b"MZ" + bytes(5000))
    check("a program is not the game", launcher.find_game(), "")
    copy = os.path.join(downloads, "from Steam", "Balatro (1).exe")
    fake_game.write(copy, "steam", front=b"MZ LOVE")
    check("a copy in Downloads", launcher.find_game(), copy)
    check("its version", launcher.look_at(copy), ("Balatro (1).exe, version 1.0.1o", True))
    patches.TESTED_VERSIONS, tested = ("9.9",), patches.TESTED_VERSIONS
    check("a version it is not made for", launcher.look_at(copy)[1], False)
    patches.TESTED_VERSIONS = tested



class BreaksOff(http.server.BaseHTTPRequestHandler):
    """Sends a file whole only the second time."""
    times = 0

    def do_GET(self):
        BreaksOff.times += 1
        self.send_response(200)
        self.send_header("Content-Length", "50000")
        self.end_headers()
        self.wfile.write(bytes(50000 if BreaksOff.times == 2 else 9000))

    def log_message(self, *args):
        pass


server = http.server.HTTPServer(("127.0.0.1", 0), BreaksOff)
threading.Thread(target=server.serve_forever, daemon=True).start()
with tempfile.TemporaryDirectory() as folder:
    build._download(f"http://127.0.0.1:{server.server_port}/tool.zip", os.path.join(folder, "tool.zip"))
    check("a download that breaks off starts again", (os.path.getsize(os.path.join(folder, "tool.zip")), BreaksOff.times), (50000, 2))
server.shutdown()

check("a download's line", launcher.clean(b"\r    [###---] 10%  1.0/9.0 MB\r    [####--] 43%  3.9/9.0 MB"), "43%  3.9/9.0 MB")
check("any other line", launcher.clean(b"  [1/3] Resources already present.\r"), "[1/3] Resources already present.")

# The scripts speak English. The launcher on the phone has its texts in PortraitText.java.
for name in ("build.py", "launcher.py", *(n for n in pack_launcher.tracked() if re.match(r"tools/\w+\.py$", n))):
    with open(os.path.join(ROOT, name), encoding="utf-8") as f:
        check(f"in English: {name}", re.findall("[\u0400-\u04ff]+", f.read()), [])

names = pack_launcher.tracked()
for needed in ("build.py", "tools/patches.py", "patches/portrait/game.lua.patch", "src/portrait_config.lua",
               "src/smali/org/love2d/android/PortraitStorageGate.smali", "android/res/xml/balatro_backup_rules.xml"):
    check(f"packed: {needed}", needed in names, True)
modules = pack_launcher.imports(names)
check("packed: the modules build.py uses", [m for m in ("zipfile", "urllib.request", "plistlib", "tarfile") if m not in modules], [])
print("all passed")
