"""What build.py changes in the base APK: the gate behind the app icon, the launcher, and
the backup rules.

    python tests/apk_patch_test.py
"""

import os
import re
import sys
import tempfile
import xml.etree.ElementTree as ET
import zipfile

ROOT = os.path.join(os.path.dirname(os.path.abspath(__file__)), "..")
sys.path.insert(0, ROOT)
import build  # noqa: E402

ANDROID = "{http://schemas.android.com/apk/res/android}"
MANIFEST = """<?xml version="1.0" encoding="utf-8" standalone="no"?>
<manifest xmlns:android="http://schemas.android.com/apk/res/android" package="com.unofficial.balatro">
    <uses-permission android:name="android.permission.INTERNET"/>
    <uses-permission android:name="android.permission.RECORD_AUDIO"/>
    <uses-permission android:maxSdkVersion="18" android:name="android.permission.WRITE_EXTERNAL_STORAGE"/>
    <application android:label="Balatro">
        <activity android:configChanges="orientation" android:exported="true" android:label="Balatro" android:launchMode="singleInstance" android:name="org.love2d.android.GameActivity" android:screenOrientation="portrait">
            <intent-filter>
                <action android:name="android.intent.action.MAIN"/>
                <category android:name="android.intent.category.LAUNCHER"/>
                <category android:name="tv.ouya.intent.category.GAME"/>
            </intent-filter>
            <intent-filter>
                <action android:name="android.hardware.usb.action.USB_DEVICE_ATTACHED"/>
            </intent-filter>
        </activity>
        <provider android:authorities="com.unofficial.balatro.saves" android:name="org.love2d.android.LoveDocumentsProvider">
        </provider>
    </application>
</manifest>
"""

GAMEACTIVITY = """.method protected onCreate(Landroid/os/Bundle;)V
    .locals 3

    const-string v0, "started"

    invoke-super {p0, p1}, Lorg/libsdl/app/SDLActivity;->onCreate(Landroid/os/Bundle;)V

    return-void
.end method

.method protected onDestroy()V
    .locals 1

    return-void
.end method
"""


def check(name, got, want):
    if got != want:
        sys.exit(f"FAIL {name}: {got!r} != {want!r}")
    print(f"ok   {name}")


def activities(manifest):
    """{activity: its intent actions}"""
    return {a.get(ANDROID + "name").split(".")[-1]: [x.get(ANDROID + "name").split(".")[-1] for x in a.iter("action")]
            for a in ET.fromstring(manifest.split("?>", 1)[1]).iter("activity")}


plain = build.patch_manifest_gate(MANIFEST)
check("the icon opens the gate", activities(plain),
      {"GameActivity": ["USB_DEVICE_ATTACHED"], "PortraitStorageGate": ["MAIN"]})
check("all-files access can be asked for", "android.permission.MANAGE_EXTERNAL_STORAGE" in plain, True)
check("an APK with the game inside does not look for other apps", "<queries>" in plain, False)
check("with Discord in it, for Discord alone", re.findall(r'<package android:name="([^"]+)"', build.patch_manifest_gate(MANIFEST, discord=True)), ["com.discord"])
check("patched once", build.patch_manifest_gate(plain), plain)

launcher = build.patch_manifest_gate(MANIFEST, launcher=True)
check("the launcher is there, for the gate alone", activities(launcher),
      {"GameActivity": ["USB_DEVICE_ATTACHED"], "PortraitStorageGate": ["MAIN"], "PortraitLauncher": []})
tree = ET.fromstring(launcher.split("?>", 1)[1])
check("and not open to other apps",
      [a.get(ANDROID + "exported") for a in tree.iter("activity") if a.get(ANDROID + "name") == build.LAUNCHER_ACTIVITY], ["false"])
check("it may see Balatro from Google Play", [p.get(ANDROID + "name") for p in tree.find("queries")], list(build.LAUNCHER_LOOKS_FOR))
check("and Discord, when that is in it", re.findall(r'<package android:name="([^"]+)"', build.patch_manifest_gate(MANIFEST, launcher=True, discord=True)),
      [*build.LAUNCHER_LOOKS_FOR, "com.discord"])
check("in a process of its own, so that the game's starts after it",
      [a.get(ANDROID + "process") for a in tree.iter("activity")], [None, None, ":launcher"])
with open(os.path.join(ROOT, "android", "java", "org", "love2d", "android", "PortraitLauncher.java"), encoding="utf-8") as fh:
    java = fh.read()
check("and looks for the same apps", re.findall(r'"([\w.]+)"', java[java.index("PACKAGES = {"):java.index("};")]),
      list(build.LAUNCHER_LOOKS_FOR))

hooked = build.patch_gameactivity_guard(GAMEACTIVITY)
check("the save folder is checked before the game starts",
      hooked.index("PortraitExternalStorage;->guard") < hooked.index('const-string v0, "started"'), True)
check("in onCreate alone", hooked.count("->guard"), 1)
check("hooked once", build.patch_gameactivity_guard(hooked), hooked)

attached = build.patch_gameactivity_discord(hooked)
check("Discord gets the activity once it is made",
      hooked.index("invoke-super") < attached.index("PortraitDiscord;->attach") < attached.index("return-void"), True)
check("attached once", build.patch_gameactivity_discord(attached), attached)

with tempfile.TemporaryDirectory() as apk:
    folder = os.path.join(apk, "smali", "org", "libsdl", "app")
    os.makedirs(folder)
    path = os.path.join(folder, "SDLActivity.smali")
    with open(path, "w", encoding="utf-8") as fh:
        fh.write(".method public setOrientationBis(IIZLjava/lang/String;)V\n    .locals 9\n    const/4 v0, 0x0\n    return-void\n.end method\n")
    build._patch_sdl_orientation(apk)
    build._patch_sdl_orientation(apk)
    with open(path, encoding="utf-8") as fh:
        body = [line.strip() for line in fh if line.strip()]

    def orientation(width, height):
        """Runs the few instructions there are, up to setRequestedOrientation."""
        reg, at = {"p1": width, "p2": height}, 2
        while not body[at].startswith("invoke-virtual"):
            word = body[at].replace(",", "").split()
            at += 1
            if word[0] == "const/4":
                reg[word[1]] = int(word[2], 16)
            elif word[0] == "goto" or (word[0] == "if-le" and reg[word[1]] <= reg[word[2]]):
                at = body.index(word[-1])
        return reg["p1"]

    check("the window's shape turns the phone: portrait, or landscape either way up",
          [orientation(720, 1280), orientation(1280, 720), orientation(800, 800)], [1, 6, 1])

with tempfile.TemporaryDirectory() as tmp:
    build._launcher_love(os.path.join(tmp, "game.love"))
    with zipfile.ZipFile(os.path.join(tmp, "game.love")) as z:
        # LÖVE names the save folder after the archive that has main.lua: game. Without one it
        # takes the program that runs it, on Android app_process64.
        check("the launcher's game.love: saves go to the folder of the game", sorted(z.namelist()), ["conf.lua", "main.lua"])

with tempfile.TemporaryDirectory() as apk:
    folder = os.path.join(apk, "smali", build.ANDROID_PACKAGE)
    os.makedirs(folder)
    for path, text in ((os.path.join(apk, "AndroidManifest.xml"), MANIFEST), (os.path.join(folder, "GameActivity.smali"), GAMEACTIVITY)):
        with open(path, "w", encoding="utf-8") as fh:
            fh.write(text)
    build._patch_gate(apk, launcher=True)
    build._patch_android_backup(apk)
    copied = {n for n in os.listdir(folder) if n.startswith("Portrait")}
    sources = os.listdir(os.path.join(ROOT, "android", "java", "org", "love2d", "android"))
    check("every class is in the APK", {n[:-5] + ".smali" for n in sources} - copied, set())

    # Each class the smali names is one of ours in the APK, or not ours at all.
    named = set()
    for name in copied:
        with open(os.path.join(folder, name), encoding="utf-8") as fh:
            named |= set(re.findall(r"Lorg/love2d/android/(Portrait[\w$]+);", fh.read()))
    check("and none is missing", {n + ".smali" for n in named} - copied, set())

    with open(os.path.join(apk, "AndroidManifest.xml"), encoding="utf-8") as fh:
        application = ET.fromstring(fh.read().split("?>", 1)[1]).find("application")
    check("backup is on", application.get(ANDROID + "allowBackup"), "true")
    check("with our rules", (application.get(ANDROID + "fullBackupContent"), application.get(ANDROID + "dataExtractionRules")),
          ("@xml/balatro_backup_rules", "@xml/balatro_data_extraction_rules"))
    left_out = {"save/ASET/", "portrait_launcher/"}
    xml = os.path.join(apk, "res", "xml")
    old = ET.parse(os.path.join(xml, "balatro_backup_rules.xml")).getroot()
    check("Android 11 and older", {e.get("path") for e in old.findall("exclude")}, left_out)
    new = ET.parse(os.path.join(xml, "balatro_data_extraction_rules.xml")).getroot()
    for section in ("cloud-backup", "device-transfer"):
        check(section, {e.get("path") for e in new.find(section).findall("exclude")}, left_out)

print("all passed")
