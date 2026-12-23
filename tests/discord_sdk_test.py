#!/usr/bin/env python3
"""Discord's SDK: the game's calls into its library, against a stand-in with the same C
interface, and tools/discord_sdk.py finding the SDK and putting it in an APK.

    python tests/discord_sdk_test.py      # needs a C compiler and luajit
"""

import hashlib
import io
import os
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
    f"{ID} type=0 on=16 start=1766500000|Балатро|Анте 3 · The Hook|1 200/5 000|balatro_logo|Balatro|icon_joker|",
    "SDK 1.11.25943, running",
    f"{ID} type=0 on=16 start=0|Балатро||1 200/5 000|balatro_logo|Balatro|icon_joker|",
    "SDK 1.11.25943, Discord is not running",
    "nil",           # after 300 more, all fine: the error is gone
    "clear",
    "drop, 0 left",  # everything given back
]


def check(name, got, want):
    if got != want:
        sys.exit(f"FAIL {name}\n       got  {got!r}\n       want {want!r}")
    print(f"ok   {name}")


def refused(name, part, call):
    try:
        call()
    except discord_sdk.Unusable as e:
        return check(name, part if part in str(e) else str(e), part)
    sys.exit(f"FAIL {name}: accepted")


with tempfile.TemporaryDirectory() as tmp:
    library = os.path.join(tmp, discord_sdk.LIBRARY)
    subprocess.run(["cc", "-shared", "-fPIC", "-Wall", "-o", library, os.path.join(ROOT, "tests", "discord_sdk", "fake_sdk.c")], check=True)
    done = subprocess.run(["luajit", "tests/discord_sdk/calls.lua"], cwd=ROOT, env={**os.environ, "LD_LIBRARY_PATH": tmp},
                          stdout=subprocess.PIPE, stderr=subprocess.STDOUT, text=True, encoding="utf-8")
    lines = done.stdout.splitlines()
    check("the game's calls: all updates arrive", (done.returncode, lines.count(WANT[3])), (0, 301))
    check("what is sent, what comes back, and nothing left behind",
          [n for i, n in enumerate(lines) if n != WANT[3] or i == lines.index(WANT[3])], WANT)

    # The SDK, as far as names go.
    def zipped(entries):
        out = io.BytesIO()
        with zipfile.ZipFile(out, "w") as z:
            for name, data in entries.items():
                z.writestr(name, data)
        return out.getvalue()

    prefab = "prefab/modules/discord_partner_sdk/libs/android."
    aar = zipped({"AndroidManifest.xml": "x", "classes.jar": "0", "libs/more.jar": "1", prefab + "arm64-v8a/libdiscord_partner_sdk.so": "arm64",
                  prefab + "arm64-v8a/libc++_shared.so": "no", prefab + "x86_64/libdiscord_partner_sdk.so": "x86"})
    sdk = zipped({"discord_social_sdk/lib/debug/discord_partner_sdk.aar": "no", "discord_social_sdk/lib/release/discord_partner_sdk.aar": aar})
    check("the .aar itself", discord_sdk.take_aar(aar) == aar, True)
    check("out of Discord's zip", discord_sdk.take_aar(sdk) == aar, True)
    refused("another zip", "C++ version", lambda: discord_sdk.take_aar(zipped({"a": "b"})))
    refused("not a zip", "damaged", lambda: discord_sdk.take_aar(b"junk"))

    downloads = os.path.join(tmp, "Downloads")
    os.makedirs(downloads)

    def put(name, data):
        with open(os.path.join(downloads, name), "wb") as f:
            f.write(data)
        return os.path.join(downloads, name)

    asked = []

    def fetch(url, key=None):
        asked.append((url, key))
        return aar

    with mock.patch.multiple(discord_sdk, DOWNLOADS=[downloads], KEPT=os.path.join(tmp, "kept", "sdk.aar"), ROOT=tmp, fetch=fetch), \
            mock.patch.dict(os.environ, {"HOME": tmp, "USERPROFILE": tmp}):
        for key in discord_sdk.KEYS:
            os.environ.pop(key, None)
        check("nothing yet", discord_sdk.ready(), False)
        refused("says how to get it", "Getting Started", discord_sdk.locate)
        put("DiscordSocialSdk-1.11.zip.crdownload", b"half")
        check("still downloading", discord_sdk.downloaded(), None)
        put("DiscordSocialSdk-1.11 (1).zip", sdk)
        kept = discord_sdk.locate()
        with open(kept, "rb") as f:
            check("found in Downloads", f.read() == aar, True)
        os.remove(os.path.join(downloads, "DiscordSocialSdk-1.11 (1).zip"))
        check("and kept for the next build", (discord_sdk.ready(), discord_sdk.locate()), (True, kept))

        env = "# mine\nexport BALATRO_DISCORD_SDK_URL=\"https://api.github.com/a\"\r\nBALATRO_DISCORD_SDK_TOKEN='key'\nPATH=/x\n"
        put("discord-sdk.env", env.encode())
        check("discord-sdk.env", discord_sdk.settings(),
              {"BALATRO_DISCORD_SDK_URL": "https://api.github.com/a", "BALATRO_DISCORD_SDK_TOKEN": "key"})
        discord_sdk.locate()
        check("through it", asked, [("https://api.github.com/a", "key")])
        put("discord-sdk.env", (env + "BALATRO_DISCORD_SDK_SHA256=" + hashlib.sha256(aar).hexdigest().upper()).encode())
        discord_sdk.locate()
        check("not downloaded again when it is here", len(asked), 1)
        put("discord-sdk.env", (env + "BALATRO_DISCORD_SDK_SHA256=00").encode())
        refused("another file than promised", "SHA256", discord_sdk.locate)

    request = discord_sdk.urllib.request.Request("https://api.github.com/a", headers={"Authorization": "Bearer key"})
    for host, seen in (("api.github.com", "Bearer key"), ("files.example", None)):
        again = discord_sdk._Redirect().redirect_request(request, None, 302, "", {}, f"https://{host}/b")
        check(f"the key after a move to {host}", again.get_header("Authorization"), seen)

    # Into an unpacked APK, with a converter that only copies.
    apk = os.path.join(tmp, "apk")
    os.makedirs(os.path.join(apk, "lib", "arm64-v8a"))
    os.makedirs(os.path.join(apk, "lib", "armeabi-v7a"))
    os.makedirs(os.path.join(apk, "smali_classes2"))
    java = os.path.join(tmp, "java")
    with open(java, "w") as f:
        f.write("#!/bin/sh\nwhile [ \"$1\" != --output ]; do shift; done\ncat \"$3\" \"$4\" > \"$2/classes.dex\"\n")
    os.chmod(java, 0o755)
    discord_sdk.add(kept, apk, java, "r8.jar")
    files = {os.path.relpath(os.path.join(base, n), apk): open(os.path.join(base, n)).read() for base, _, names in os.walk(apk) for n in names}
    check("the libraries this APK has room for, and every class", files,
          {"lib/arm64-v8a/libdiscord_partner_sdk.so": "arm64", "classes3.dex": "01"})
    check("nothing else left", os.path.exists(apk + "-discord"), False)
print("all passed")
