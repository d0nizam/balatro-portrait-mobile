"""External-storage APK patch: manifest, GameActivity hook and injected smali.

    python tests/external_storage_test.py
"""

import os
import shutil
import sys
import tempfile

ROOT = os.path.join(os.path.dirname(os.path.abspath(__file__)), "..")
sys.path.insert(0, ROOT)
import build  # noqa: E402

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


def raises(name, fn):
    try:
        fn()
    except RuntimeError:
        print(f"ok   {name}")
        return
    sys.exit(f"FAIL {name}: no RuntimeError")


patched = build.patch_manifest_external_storage(MANIFEST)
check("MANAGE_EXTERNAL_STORAGE added",
      'android:name="android.permission.MANAGE_EXTERNAL_STORAGE"' in patched, True)
check("gate is a launcher activity",
      'android:name="org.love2d.android.PortraitStorageGate"' in patched
      and patched.index("PortraitStorageGate") < patched.index("com.unofficial.balatro.saves"),
      True)
game_start = patched.index('android:name="org.love2d.android.GameActivity"')
game_end = patched.index("</activity>", game_start)
game_block = patched[game_start:game_end]
check("GameActivity no longer handles MAIN/LAUNCHER",
      "android.intent.action.MAIN" not in game_block, True)
check("GameActivity keeps USB attach filter",
      "android.hardware.usb.action.USB_DEVICE_ATTACHED" in game_block, True)
check("manifest patch is idempotent",
      build.patch_manifest_external_storage(patched), patched)

hooked = build.patch_gameactivity_external_storage(GAMEACTIVITY)
check("ensure() injected before GameActivity onCreate body",
      hooked.index("PortraitExternalStorage;->ensure") < hooked.index('const-string v0, "started"'), True)
check("ensure() injected only into onCreate",
      hooked.count("PortraitExternalStorage;->ensure"), 1)
check("onDestroy untouched",
      hooked[hooked.index(".method protected onDestroy"):],
      GAMEACTIVITY[GAMEACTIVITY.index(".method protected onDestroy"):])
check("GameActivity patch is idempotent",
      build.patch_gameactivity_external_storage(hooked), hooked)

for parts in build.EXTERNAL_STORAGE_SMALI:
    path = os.path.join(ROOT, "src", "smali", *parts)
    check(f"{parts[-1]} exists", os.path.isfile(path), True)
    with open(path, encoding="utf-8") as fh:
        data = fh.read()
    check(f"{parts[-1]} has a class declaration", data.lstrip().startswith(".class"), True)

with open(os.path.join(ROOT, "src", "smali", "org", "love2d", "android",
                       "PortraitExternalStorage.smali"), encoding="utf-8") as fh:
    external_smali = fh.read()
check("ensure(Context) is present",
      ".method public static ensure(Landroid/content/Context;)V" in external_smali, True)
check("external storage uses shared Documents folder",
      "Documents/Balatro/game/save" in external_smali, True)
check("setup writes the mod-dir marker",
      '".portrait_mod_dir"' in external_smali, True)
check("setup creates a symlink for the save folder",
      "Landroid/system/Os;->symlink" in external_smali, True)
check("setup migrates legacy mods",
      "migrateLegacyMods" in external_smali, True)

with open(os.path.join(ROOT, "src", "smali", "org", "love2d", "android",
                       "PortraitStorageGate.smali"), encoding="utf-8") as fh:
    gate_smali = fh.read()
check("gate implements Runnable", "implements Ljava/lang/Runnable;" in gate_smali, True)
check("gate opens all-files settings",
      "android.settings.MANAGE_APP_ALL_FILES_ACCESS_PERMISSION" in gate_smali, True)
check("gate starts GameActivity",
      "org.love2d.android.GameActivity" in gate_smali, True)

for name in ("portrait-mobile", "portrait"):
    with open(os.path.join(ROOT, "patches", name, "main.lua.patch"),
              encoding="utf-8") as fh:
        main_patch = fh.read()
    check(f"{name} mod sync recognises the patched mod-dir marker",
          'love.filesystem.getInfo(".portrait_mod_dir")' in main_patch, True)
    check(f"{name} mod sync keeps the Zygisk ASET fallback",
          '"/ASET/Mods"' in main_patch, True)

# liblove builds LOVELY_MOD_DIR from SDL_AndroidGetInternalStoragePath() plus
# this string. It must move from save/ASET/Mods to save/game/Mods, which is
# where the save symlink points.
sample = b"prefix\x00/save/ASET/Mods\x00vibrate\x00suffix"
with tempfile.TemporaryDirectory() as tmp:
    lib = os.path.join(tmp, "liblove.so")
    with open(lib, "wb") as fh:
        fh.write(sample)
    build.patch_love_mod_dir(lib)
    with open(lib, "rb") as fh:
        got = fh.read()
    check("liblove mod dir patched in place",
          got, sample.replace(b"/save/ASET/Mods\x00", b"/save/game/Mods\x00"))
    check("liblove patch keeps the file length", len(got), len(sample))
    build.patch_love_mod_dir(lib)
    with open(lib, "rb") as fh:
        check("liblove patch is idempotent", fh.read(), got)

    missing = os.path.join(tmp, "missing.so")
    with open(missing, "wb") as fh:
        fh.write(b"no path here")
    raises("liblove patch rejects a library without the path",
           lambda: build.patch_love_mod_dir(missing))

    twice = os.path.join(tmp, "twice.so")
    with open(twice, "wb") as fh:
        fh.write(sample + sample)
    raises("liblove patch rejects duplicate paths",
           lambda: build.patch_love_mod_dir(twice))

# The full patch helper wires smali, manifest, GameActivity and every ABI.
with tempfile.TemporaryDirectory() as tmp:
    apk = os.path.join(tmp, "apk")
    os.makedirs(os.path.join(apk, "smali", "org", "love2d", "android"))
    with open(os.path.join(apk, "AndroidManifest.xml"), "w", encoding="utf-8") as fh:
        fh.write(MANIFEST)
    with open(os.path.join(apk, "smali", "org", "love2d", "android",
                           "GameActivity.smali"), "w", encoding="utf-8") as fh:
        fh.write(GAMEACTIVITY)
    for abi in ("arm64-v8a", "armeabi-v7a"):
        libdir = os.path.join(apk, "lib", abi)
        os.makedirs(libdir)
        with open(os.path.join(libdir, "liblove.so"), "wb") as fh:
            fh.write(sample)
    build._patch_external_storage(apk)
    for abi in ("arm64-v8a", "armeabi-v7a"):
        with open(os.path.join(apk, "lib", abi, "liblove.so"), "rb") as fh:
            data = fh.read()
        check(f"{abi} liblove patched by helper",
              b"/save/ASET/Mods\x00" not in data and b"/save/game/Mods\x00" in data, True)
    check("helper copies storage smali",
          os.path.isfile(os.path.join(apk, "smali", "org", "love2d", "android",
                                      "PortraitExternalStorage.smali")), True)
    with open(os.path.join(apk, "AndroidManifest.xml"), encoding="utf-8") as fh:
        manifest = fh.read()
    check("helper patches manifest", "PortraitStorageGate" in manifest, True)
    with open(os.path.join(apk, "smali", "org", "love2d", "android",
                           "GameActivity.smali"), encoding="utf-8") as fh:
        game_smali = fh.read()
    check("helper hooks GameActivity", "PortraitExternalStorage;->ensure" in game_smali, True)
    build._patch_external_storage(apk)
    check("helper can run twice", True, True)
