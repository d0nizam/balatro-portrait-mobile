# External storage patch

`build.py` adds two small Android classes to the Lovely APK and patches the
base APK so saves and mods live in shared storage on Android 11+:

```text
/storage/emulated/0/Documents/Balatro/game/save/
/storage/emulated/0/Documents/Balatro/game/save/Mods/
```

How it works:

- `PortraitStorageGate` is the launcher activity. On Android 11+ it asks for
  all-files access, runs `PortraitExternalStorage.ensure()` on a background
  thread, then starts `GameActivity`.
- `PortraitExternalStorage.ensure()` copies old private saves and mods into
  `Documents/Balatro/game/save/`, then makes `<files>/save/game` a symlink to
  that folder. The old private folders stay beside it with a
  `.pre-external-<timestamp>` suffix.
- `GameActivity.onCreate` calls `ensure()` again before `super.onCreate`, so
  LÖVE always starts with the right layout (and the setup also runs on Android
  10 and older, where it only moves `ASET/Mods/` to `game/Mods/`).
- `build.py` patches the `/save/ASET/Mods` string in every ABI's `liblove.so`
  to `/save/game/Mods`. That is the path liblove puts in `LOVELY_MOD_DIR`, so
  Lovely reads mods through the same save-folder symlink as LÖVE.
- `src/main.lua` checks for the `.portrait_mod_dir` marker in the save folder
  and leaves bundled mods in `Mods/` there. The Zygisk module does not carry
  that marker, so it keeps using `ASET/Mods/`.

## Regenerating the smali

`build.py` only copies the generated `.smali` files from
`src/smali/org/love2d/android/`; it does not need javac or d8. After editing the
Java files here, compile them with an Android SDK and copy the disassembled
smali back:

```sh
javac -source 8 -target 8 -classpath "$ANDROID_JAR" -d classes \
  org/love2d/android/PortraitExternalStorage.java \
  org/love2d/android/PortraitStorageGate.java
d8 --min-api 21 --lib "$ANDROID_JAR" --output dex \
  classes/org/love2d/android/PortraitExternalStorage.class \
  classes/org/love2d/android/PortraitStorageGate.class
baksmali disassemble dex/classes.dex -o smali
cp smali/org/love2d/android/PortraitExternalStorage.smali \
   smali/org/love2d/android/PortraitStorageGate.smali \
   ../../../src/smali/org/love2d/android/
```

Run `python tests/external_storage_test.py` after regenerating; it checks the
manifest patch, the `GameActivity` hook, the marker used by `main.lua`, and the
`liblove.so` string patch.


## Android Auto Backup

The APK keeps `android:allowBackup="true"` for other private app data, while
excluding the legacy mod directory (`files/save/ASET/`) and the private
`files/save/game/Mods/` directory used on Android 10 and older. Android 11+
uses the shared `Documents/Balatro/game/save` directory; that public shared
folder is outside this app-private Auto Backup policy. The rules are supplied
for both pre-Android 12 (`fullBackupContent`) and Android 12+
(`dataExtractionRules`), including device-to-device transfer.
