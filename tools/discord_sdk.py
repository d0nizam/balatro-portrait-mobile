#!/usr/bin/env python3
"""Discord's SDK in the APK, with nothing to do for whoever builds or plays.

An APK needs three files of it: the library for each kind of phone, and the Java classes in
Android's format. The launcher APK of this project's releases has them inside, so a build
takes them from there. The SDK alone is Discord's to hand out and never in this repository.

Only a new version of the SDK needs the SDK: download it from Discord, put its
discord_partner_sdk.aar in balatro-mobile-maker/ and build. The build stops and says what
PARTS is for that version; with that in place it goes on.
"""

import hashlib
import os
import re
import shutil
import subprocess
import tempfile
import zipfile

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
WORKDIR = os.path.join(ROOT, "balatro-mobile-maker")
AAR = os.path.join(WORKDIR, "discord_partner_sdk.aar")
LAUNCHER = os.path.join(WORKDIR, "discord-from-launcher.apk")
LAUNCHER_URL = "https://github.com/d0nizam/balatro-portrait-mobile/releases/latest/download/balatro-portrait-launcher.apk"
LIBRARY = "libdiscord_partner_sdk.so"

# SDK 1.11.25943, and its classes as D8 8.9.35 writes them.
PARTS = {
    "lib/arm64-v8a/" + LIBRARY: "17e1b888e6f8857a77b02e80386fb5bfa2066a09800421e0516751b806a5284c",
    "lib/armeabi-v7a/" + LIBRARY: "1551bb20710a16f7c0d71be2a1207725deb341cb2535ed47240aaf03994c8275",
    "classes.dex": "a0943d2be252a39deb501e46abb00fa18eed5e72c5439ae8b01388422e20297c",
}


def _sum(data):
    return hashlib.sha256(data).hexdigest()


def from_apk(path):
    """The parts in an APK that has Discord inside, whatever number its classes have there."""
    with zipfile.ZipFile(path) as z:
        found = {n: z.read(n) for n in z.namelist() if n in PARTS and n != "classes.dex"}
        for name in z.namelist():
            if re.fullmatch(r"classes\d*\.dex", name):
                data = z.read(name)
                if _sum(data) == PARTS["classes.dex"]:
                    found["classes.dex"] = data
    return found


def from_aar(path, java, r8):
    """The parts out of the SDK itself."""
    with zipfile.ZipFile(path) as z, tempfile.TemporaryDirectory() as tmp:
        found = {name: z.read("jni/" + name[len("lib/"):]) for name in PARTS if name != "classes.dex"}
        jars = []
        for name in sorted(z.namelist()):
            if re.fullmatch(r"libs/[^/]+\.jar", name):
                jars.append(z.extract(name, tmp))
        subprocess.run([java, "-cp", r8, "com.android.tools.r8.D8", "--release", "--min-api", "21", "--output", tmp, *jars],
                       check=True, stdout=subprocess.DEVNULL, stderr=subprocess.DEVNULL)
        with open(os.path.join(tmp, "classes.dex"), "rb") as f:
            found["classes.dex"] = f.read()
    return found


def sums(parts):
    return "\n".join(f'    "{name}": "{_sum(parts[name])}",' for name in PARTS if name in parts)


def fits(parts):
    return {name: _sum(data) for name, data in parts.items()} == PARTS


def find(download, java, r8):
    """The parts for an APK, or None. `download(url, path)` says whether it got the file."""
    if os.path.isfile(AAR):
        parts = from_aar(AAR, java, r8)
        if not fits(parts):
            raise RuntimeError("another version of Discord's SDK. PARTS in tools/discord_sdk.py for it:\n" + sums(parts))
        return parts
    for attempt in range(2):
        if os.path.isfile(LAUNCHER):
            try:
                parts = from_apk(LAUNCHER)
                if fits(parts):
                    return parts
            except zipfile.BadZipFile:
                pass
            os.remove(LAUNCHER)
        if attempt or not download(LAUNCHER_URL, LAUNCHER):
            return None
    return None


def add(parts, apk):
    """Put them in an unpacked APK. Its own classes stay first: smali/ is classes.dex,
    smali_classes2/ classes2.dex and so on."""
    number = 2
    while os.path.exists(os.path.join(apk, f"smali_classes{number}")):
        number += 1
    for name, data in parts.items():
        path = os.path.join(apk, f"classes{number}.dex" if name == "classes.dex" else name)
        if os.path.isdir(os.path.dirname(path)):
            with open(path, "wb") as f:
                f.write(data)
