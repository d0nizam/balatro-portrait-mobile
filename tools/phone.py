#!/usr/bin/env python3
"""Put the APK that build.py made on a phone over USB, and open the game there.

    python tools/phone.py [APK]

It waits for a phone with USB debugging on. adb is the one on PATH, or Google's own,
downloaded once next to the APK. Every line it prints is also what the PC launcher shows.
"""

import os
import shutil
import subprocess
import sys
import time
import zipfile

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
sys.path.insert(0, ROOT)
import build  # noqa: E402

WORKDIR = os.path.join(ROOT, "balatro-mobile-maker")
APK = os.path.join(WORKDIR, "balatro-aligned-debugSigned.apk")
ADB = os.path.join(WORKDIR, "platform-tools", "adb.exe" if os.name == "nt" else "adb")

CONNECT = ("Connect the phone with a cable and turn on USB debugging: Settings > About phone, tap Build number "
           "seven times, then Developer options > USB debugging.")
ALLOW = "The phone asks whether to allow USB debugging. Tap Allow there."
INSTALLING = "Installing on the phone..."
OPEN = "Balatro is open on the phone."
REFUSED = {
    "INSTALL_FAILED_UPDATE_INCOMPATIBLE": "The Balatro on the phone is signed with another key. Uninstall it there and try again. "
                                          "Saves in Documents/Balatro stay.",
    "INSTALL_FAILED_USER_RESTRICTED": "The phone did not allow it. Accept the question on its screen; on Xiaomi, Redmi and Poco "
                                      "first turn on Developer options > Install via USB.",
    "INSTALL_FAILED_INSUFFICIENT_STORAGE": "There is not enough free space on the phone.",
}


def say(text):
    print(text, flush=True)


def get_adb():
    found = shutil.which("adb")
    if found or os.path.isfile(ADB):
        return found or ADB
    os.makedirs(WORKDIR, exist_ok=True)
    archive = os.path.join(WORKDIR, "platform-tools.zip")
    build._download(build.ADB_URL, archive)
    with zipfile.ZipFile(archive) as z:
        z.extractall(WORKDIR)
    os.remove(archive)
    os.chmod(ADB, 0o755)
    return ADB


def run(*command):
    done = subprocess.run(command, stdin=subprocess.DEVNULL, stdout=subprocess.PIPE, stderr=subprocess.STDOUT)
    return done.stdout.decode("utf-8", "replace")


def states(listing):
    """{serial: state} of `adb devices`: "device" is a phone that can be used."""
    return dict(line.split("\t")[:2] for line in listing.splitlines() if "\t" in line)


def wait(adb):
    said = None
    while True:
        phones = states(run(adb, "devices"))
        for serial, state in phones.items():
            if state == "device":
                return serial
        text = ALLOW if "unauthorized" in phones.values() else CONNECT
        if text != said:
            say(text)
        said = text
        time.sleep(2)


def refusal(output):
    """Why the phone did not take it, in words, or what adb said last."""
    for code, text in REFUSED.items():
        if code in output:
            return text
    return "The phone did not take it: " + (output.strip().splitlines() or ["adb gave no reason"])[-1].strip()


def main():
    apk = sys.argv[1] if len(sys.argv) > 1 else APK
    if not os.path.isfile(apk):
        sys.exit(f"{apk} is not there. Make it first: python build.py")
    adb = get_adb()
    serial = wait(adb)
    say(INSTALLING)
    output = run(adb, "-s", serial, "install", "-r", apk)
    if "Success" not in output:
        say(refusal(output))
        sys.exit(1)
    # What a tap on the icon does.
    output = run(adb, "-s", serial, "shell", "am", "start", "-a", "android.intent.action.MAIN", "-c",
                 "android.intent.category.LAUNCHER", "-n", "com.unofficial.balatro/" + build.GATE_ACTIVITY)
    say("Installed. Open Balatro on the phone." if "Error" in output else OPEN)


if __name__ == "__main__":
    main()
