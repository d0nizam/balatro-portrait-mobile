#!/usr/bin/env python3
"""Discord's SDK for an APK built here: finding it, and putting its Android part in.

    python tools/discord_sdk.py      # is there one, and is it the right file?

The SDK is Discord's to hand out, so it is never in this repository. `locate` takes the
first of these: $BALATRO_DISCORD_SDK_ZIP; the address in a discord-sdk.env (see
discord-rpc/sdk.env.example); the newest download in Downloads; the one used last time; and
with someone at the keyboard it opens Discord's page and waits for the download. Any of them
can be Discord's zip or the discord_partner_sdk.aar out of it.

The launcher app does the same on the phone: android/java/.../PortraitDiscord.java.
"""

import glob
import hashlib
import io
import os
import re
import shutil
import subprocess
import sys
import time
import urllib.error
import urllib.parse
import urllib.request
import webbrowser
import zipfile

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
AAR = "discord_partner_sdk.aar"
LIBRARY = "libdiscord_partner_sdk.so"
KEPT = os.path.join(ROOT, "balatro-mobile-maker", AAR)
PORTAL = "https://discord.com/developers/applications"
STEPS = f"""  Discord needs a file that only Discord gives out. It is free, and you do this once:
    1. Open {PORTAL} and sign in.
    2. New Application: any name will do.
    3. In it, Discord Social SDK > Getting Started: fill in the form and press Submit.
    4. Then Downloads: the newest version, for C++. Leave it in Downloads."""
KEYS = ("BALATRO_DISCORD_SDK_URL", "BALATRO_DISCORD_SDK_TOKEN", "BALATRO_DISCORD_SDK_SHA256", "BALATRO_DISCORD_SDK_ZIP")
DOWNLOADS = [os.path.join(os.path.expanduser("~"), *path) for path in (("storage", "downloads"), ("Downloads",), ("Download",))]
NAMES = re.compile(r"(DiscordSocialSdk.*\.(zip|aar)|discord_social_sdk.*\.zip|discord_partner_sdk.*\.aar)$", re.IGNORECASE)
WAIT = 900


class Unusable(Exception):
    """What to tell the builder."""


def settings():
    """The KEYS from the environment, then from the first discord-sdk.env that has them."""
    found = {key: os.environ[key].strip() for key in KEYS if os.environ.get(key, "").strip()}
    home = os.path.expanduser("~")
    for path in (os.path.join(home, ".discord-sdk-env"), os.path.join(ROOT, "discord-rpc", "sdk.env"), os.path.join(ROOT, "discord-sdk.env"),
                 *(os.path.join(folder, "discord-sdk.env") for folder in DOWNLOADS)):
        if not os.path.isfile(path):
            continue
        with open(path, encoding="utf-8") as f:
            for key, value in re.findall(r"^[ \t]*(?:export[ \t]+)?(\w+)=[ \t]*(.*?)[ \t\r]*$", f.read(), re.MULTILINE):
                if key in KEYS and value.strip("'\""):
                    found.setdefault(key, value.strip("'\""))
    return found


def downloaded():
    """The newest SDK in Downloads, or None."""
    files = [path for folder in DOWNLOADS for path in glob.glob(os.path.join(folder, "*")) if NAMES.match(os.path.basename(path))]
    return max(files, key=os.path.getmtime, default=None)


class _Redirect(urllib.request.HTTPRedirectHandler):
    """GitHub passes the file on to another host, which must not see the key."""

    def redirect_request(self, req, fp, code, msg, headers, newurl):
        if not newurl.startswith("https://"):
            raise Unusable("The address of the SDK leads to one without https.")
        new = super().redirect_request(req, fp, code, msg, headers, newurl)
        if urllib.parse.urlsplit(newurl).netloc != urllib.parse.urlsplit(req.full_url).netloc:
            new.remove_header("Authorization")
        return new


def fetch(url, key=None):
    if not url.startswith("https://"):
        raise Unusable("BALATRO_DISCORD_SDK_URL has to start with https://")
    # GitHub gives the file itself, not a description of it, only for this Accept.
    request = urllib.request.Request(url, headers={"Accept": "application/octet-stream", "User-Agent": "balatro-portrait-mobile"})
    if key:
        request.add_header("Authorization", "Bearer " + key)
    print("  Downloading Discord's SDK from your own copy ...")
    try:
        with urllib.request.build_opener(_Redirect()).open(request, timeout=180) as response:
            return response.read()
    except urllib.error.URLError as e:
        raise Unusable(f"Discord's SDK was not downloaded ({getattr(e, 'code', None) or e.reason}). Check the address and the key.") from None


def take_aar(data):
    """The .aar in `data`, which is the .aar or Discord's zip."""
    try:
        with zipfile.ZipFile(io.BytesIO(data) if isinstance(data, bytes) else data) as z:
            names = z.namelist()
            if "AndroidManifest.xml" not in names:
                inside = sorted((n for n in names if n.split("/")[-1] == AAR), key=lambda n: "/release/" not in n)
                if not inside:
                    raise Unusable("This is not Discord's SDK for Android. In Downloads on Discord's page choose the C++ version.")
                return take_aar(z.read(inside[0]))
            if not any(n.endswith("/" + LIBRARY) for n in names):
                raise Unusable(f"There is no {LIBRARY} in this file.")
    except zipfile.BadZipFile:
        raise Unusable("Discord's SDK is damaged. Download it again.") from None
    if isinstance(data, bytes):
        return data
    with open(data, "rb") as f:
        return f.read()


def _wait_for_download():
    print(STEPS)
    opener = shutil.which("termux-open-url")
    if opener:
        subprocess.run([opener, PORTAL], check=False)
    else:
        webbrowser.open(PORTAL)
    print("  Waiting for it. Ctrl+C to stop.")
    end = time.monotonic() + WAIT
    while time.monotonic() < end:
        if downloaded():
            return downloaded()
        time.sleep(2)
    raise Unusable("Discord's SDK did not arrive in Downloads. Build again when it is there.")


def locate(ask=False):
    """The path of the .aar. Raises Unusable when there is none."""
    own = settings()
    wanted = own.get("BALATRO_DISCORD_SDK_SHA256", "").lower()

    def kept_fits():
        if not os.path.isfile(KEPT):
            return False
        with open(KEPT, "rb") as f:
            return not wanted or hashlib.sha256(f.read()).hexdigest() == wanted

    if own.get("BALATRO_DISCORD_SDK_ZIP"):
        source = os.path.expanduser(own["BALATRO_DISCORD_SDK_ZIP"])
        if not os.path.isfile(source):
            raise Unusable(f"BALATRO_DISCORD_SDK_ZIP: no such file: {source}")
    elif own.get("BALATRO_DISCORD_SDK_URL"):
        if wanted and kept_fits():
            return KEPT
        source = fetch(own["BALATRO_DISCORD_SDK_URL"], own.get("BALATRO_DISCORD_SDK_TOKEN"))
    else:
        source = downloaded()
        if not source and kept_fits():
            return KEPT
        if not source and not ask:
            raise Unusable("There is no Discord SDK here yet.\n" + STEPS)
        source = source or _wait_for_download()

    aar = take_aar(source)
    if wanted and hashlib.sha256(aar).hexdigest() != wanted:
        raise Unusable("The file is not the one BALATRO_DISCORD_SDK_SHA256 describes.")
    os.makedirs(os.path.dirname(KEPT), exist_ok=True)
    with open(KEPT, "wb") as f:
        f.write(aar)
    return KEPT


def ready():
    """True when locate() will find one without help."""
    return bool({"BALATRO_DISCORD_SDK_ZIP", "BALATRO_DISCORD_SDK_URL"} & set(settings()) or downloaded() or os.path.isfile(KEPT))


def add(aar, apk, java, r8):
    """Put the SDK's libraries and classes in an unpacked APK, for the ABIs it has."""
    with zipfile.ZipFile(aar) as z:
        jars = [n for n in z.namelist() if n == "classes.jar" or re.fullmatch(r"libs/[^/]+\.jar", n)]
        for abi in os.listdir(os.path.join(apk, "lib")):
            for name in z.namelist():
                parts = name.split("/")
                # The app has its own C++ library, and all in one process must share it.
                if parts[-1].endswith(".so") and parts[-1] != "libc++_shared.so" and {abi, "android." + abi} & set(parts):
                    with open(os.path.join(apk, "lib", abi, parts[-1]), "wb") as f:
                        f.write(z.read(name))
        work = apk + "-discord"
        shutil.rmtree(work, ignore_errors=True)
        os.makedirs(os.path.join(work, "dex"))
        paths = []
        for number, name in enumerate(jars):
            paths.append(os.path.join(work, f"{number}.jar"))
            with open(paths[-1], "wb") as f:
                f.write(z.read(name))
    done = subprocess.run([java, "-cp", r8, "com.android.tools.r8.D8", "--release", "--min-api", "21", "--output", os.path.join(work, "dex"), *paths],
                          stdout=subprocess.PIPE, stderr=subprocess.STDOUT, text=True)
    if done.returncode:
        raise Unusable("Discord's classes were not converted:\n" + done.stdout)
    # After the APK's own: classes.dex is smali/, classes2.dex smali_classes2/ and so on.
    number = 2
    for name in sorted(os.listdir(os.path.join(work, "dex"))):
        while os.path.exists(os.path.join(apk, f"smali_classes{number}")) or os.path.exists(os.path.join(apk, f"classes{number}.dex")):
            number += 1
        shutil.copy(os.path.join(work, "dex", name), os.path.join(apk, f"classes{number}.dex"))
    shutil.rmtree(work)


if __name__ == "__main__":
    try:
        print("  Discord's SDK: " + locate())
    except Unusable as e:
        sys.exit(f"  {e}")
