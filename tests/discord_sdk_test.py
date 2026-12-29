#!/usr/bin/env python3
"""Discord's SDK: the game's calls into its library, against a stand-in with the same C
interface, and tools/discord_sdk.py getting its parts and putting them in an APK.

    python tests/discord_sdk_test.py      # needs a C compiler and luajit
"""

import hashlib
import os
import shutil
import subprocess
import sys
import tempfile
import zipfile
from unittest import mock

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
sys.path.insert(0, os.path.join(ROOT, "tools"))
import discord_sdk  # noqa: E402

ID = "1584301502133051394"
WANT = [
    "true\tSDK 1.11.25943, loaded",
    f"{ID} type=0 on=16 start=1766500000|Балатро|Анте 3 · The Hook|1 200/5 000|1585855456327499797|Balatro|1584508456302547004|",
    "SDK 1.11.25943, running",
    f"{ID} type=0 on=16 start=0|Балатро||1 200/5 000|1585855456327499797|Balatro|1584508456302547004|",
    "SDK 1.11.25943, Discord is not running",
    "nil",           # after 300 more, all fine: the error is gone
    "clear",
    "drop, 0 left",  # everything given back
]


def check(name, got, want):
    if got != want:
        sys.exit(f"FAIL {name}\n       got  {got!r}\n       want {want!r}")
    print(f"ok   {name}")


with tempfile.TemporaryDirectory() as tmp:
    library = os.path.join(tmp, discord_sdk.LIBRARY)
    subprocess.run(["cc", "-shared", "-fPIC", "-Wall", "-o", library, os.path.join(ROOT, "tests", "discord_sdk", "fake_sdk.c")], check=True)
    done = subprocess.run(["luajit", "tests/discord_sdk/calls.lua"], cwd=ROOT, env={**os.environ, "LD_LIBRARY_PATH": tmp},
                          stdout=subprocess.PIPE, stderr=subprocess.STDOUT, text=True, encoding="utf-8")
    lines = done.stdout.splitlines()
    check("the game's calls: all updates arrive", (done.returncode, lines.count(WANT[3])), (0, 301))
    check("what is sent, what comes back, and nothing left behind",
          [n for i, n in enumerate(lines) if n != WANT[3] or i == lines.index(WANT[3])], WANT)

    # The parts of the SDK, as far as names go.
    arm64, arm, classes = "lib/arm64-v8a/" + discord_sdk.LIBRARY, "lib/armeabi-v7a/" + discord_sdk.LIBRARY, "classes.dex"
    parts = {arm64: b"arm64", arm: b"arm", classes: b"Discord's classes"}

    def zipped(name, entries):
        path = os.path.join(tmp, name)
        with zipfile.ZipFile(path, "w") as z:
            for entry, data in entries.items():
                z.writestr(entry, data)
        return path

    launcher = zipped("launcher.apk", {classes: "the app's own", "classes2.dex": parts[classes], arm64: parts[arm64], arm: parts[arm],
                                       "lib/arm64-v8a/liblove.so": "LOVE"})
    older = zipped("older.apk", {classes: "the app's own", arm64: "older", arm: parts[arm], "classes2.dex": "older"})
    asked = []

    def server(answer):
        def download(url, dest):
            asked.append(url)
            if answer:
                shutil.copy(answer, dest)
            return bool(answer)
        return download

    def find(answer=None):
        asked.clear()
        return discord_sdk.find(server(answer), java, "r8.jar"), len(asked)

    # A converter that only copies.
    java = os.path.join(tmp, "java")
    with open(java, "w") as f:
        f.write("#!/bin/sh\nwhile [ \"$1\" != --output ]; do shift; done\ncat \"$3\" \"$4\" > \"$2/classes.dex\"\n")
    os.chmod(java, 0o755)

    with mock.patch.multiple(discord_sdk, AAR=os.path.join(tmp, "discord_partner_sdk.aar"), LAUNCHER=os.path.join(tmp, "kept.apk"),
                             PARTS={name: hashlib.sha256(data).hexdigest() for name, data in parts.items()}):
        check("no release yet, or no network: no Discord", find(), (None, 1))
        check("a launcher without it, or with another version", find(older), (None, 1))
        check("out of the launcher", find(launcher), (parts, 1))
        check("downloaded once", find(launcher), (parts, 0))
        with open(discord_sdk.LAUNCHER, "wb") as f:
            f.write(b"half a file")
        check("a damaged one is downloaded again", find(launcher), (parts, 1))
        zipped("discord_partner_sdk.aar", {"libs/a.jar": "Discord's ", "libs/b.jar": "classes", "jni/arm64-v8a/" + discord_sdk.LIBRARY: "arm64",
                                           "jni/armeabi-v7a/" + discord_sdk.LIBRARY: "arm", "jni/x86/" + discord_sdk.LIBRARY: "x86"})
        check("out of the SDK, when it is here", find(), (parts, 0))
        zipped("discord_partner_sdk.aar", {"libs/a.jar": "New", "libs/b.jar": "", "jni/arm64-v8a/" + discord_sdk.LIBRARY: "arm64",
                                           "jni/armeabi-v7a/" + discord_sdk.LIBRARY: "arm"})
        try:
            find()
            sys.exit("FAIL another SDK: accepted")
        except RuntimeError as e:
            check("another SDK: the build stops and says what to put in PARTS", hashlib.sha256(b"New").hexdigest() in str(e), True)

    apk = os.path.join(tmp, "apk")
    os.makedirs(os.path.join(apk, "lib", "arm64-v8a"))
    os.makedirs(os.path.join(apk, "smali_classes2"))
    discord_sdk.add(parts, apk)
    files = {os.path.relpath(os.path.join(base, n), apk): open(os.path.join(base, n), "rb").read() for base, _, names in os.walk(apk) for n in names}
    check("into an APK: the libraries it has room for, the classes after its own", files, {arm64: b"arm64", "classes3.dex": b"Discord's classes"})
print("all passed")
