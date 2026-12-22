# Mod Support

Balatro Portrait Mobile has two Android paths. They use different package names,
so their mod folders are different.

## Path A: Rootless APK builder

The normal path for most players.

- Package name: `com.unofficial.balatro`
- Mod runtime: Lovely is always embedded in Android builds
- Root: not required
- On Android 11 and newer, saves and mods live in shared storage:
  - Saves: `/storage/emulated/0/Documents/Balatro/game/save/`
  - Mods: `/storage/emulated/0/Documents/Balatro/game/save/Mods/`
- On Android 10 and older the app keeps using its private storage:
  - Saves: `/data/user/0/com.unofficial.balatro/files/save/game/`
  - Mods: `/data/user/0/com.unofficial.balatro/files/save/game/Mods/`

### First launch: allow all files access

On Android 11 and newer the app opens the **All files access** screen on the
first launch. Turn it on for Balatro and come back; the game starts after that.
This is what lets saves and mods sit in `Documents/Balatro/game/save/`, where any
file manager can reach them. If you deny it, the app closes and asks again next
time.

Saves and mods from an older install are copied to
`Documents/Balatro/game/save/` on the first launch. The old private folders are
kept beside them with a `.pre-external-<timestamp>` suffix. On Android 10 and
older, mods in `ASET/Mods/` move to `files/save/game/Mods/` on the first launch
and the old folder is kept as a backup.

### Bundle Steamodded at build time (easiest)

Most mods need Steamodded, and the build can fetch and bundle it for you:

```sh
python build.py --steamodded           # the release this build is tested with
python build.py --steamodded latest    # the newest release (may not be tested yet)
python build.py --steamodded <tag>     # a specific release
```

The tested release is the one the headless suite runs against
(`python tools/headless/run.py --scenario all,mods --mods smods-...`); the
README lists which mods were run with it.

It installs itself on the first launch. Restart the game once and Steamodded is
active.

Mods from a build before 1.0.1 were in `game/Mods/`. They are copied into the
mod folder on the first launch and load from the second.

### Install mods with Balatro Mod Manager

[Balatro Mod Manager for Android](https://github.com/danitsdev/balatro-mod-manager-android)
installs, updates and removes mods from Thunderstore on the phone. Open the game
once, then point the manager at `Documents/Balatro/game/save/Mods/` (Android 11+)
or at `files/save/game/Mods/` in the Balatro app's folder (Android 10 and older).

### Install mods without root

1. Build and install the APK from `python build.py`.
2. Launch the game once and allow all files access (Android 11+).
3. Open `Documents/Balatro/game/save/Mods/` in any file manager. On Android 11+
   this is a normal folder in Documents; no special app-folder access is needed.
4. Copy mod folders there.
5. Restart Balatro.

On Android 10 and older, use Material Files -> **Add storage...** ->
**External storage** -> pick the **Balatro** app -> **Use this folder**, then
open `game/Mods/`.

### Install mods with root

On Android 11 and newer, copy mod folders to:

```text
/storage/emulated/0/Documents/Balatro/game/save/Mods/
```

On Android 10 and older:

```text
/data/user/0/com.unofficial.balatro/files/save/game/Mods/
```

## Path B: Experimental Zygisk module

The root-only path for the official Google Play app.

- Package name: `com.playstack.balatro.android`
- Root and Zygisk: required
- APK patching/re-signing: not used
- Current scope: portrait injection, orientation lock, shader/resource payload
- Modding: experimental. Lovely is built into the module and starts when the
  app's Mods folder has mods in it

Put mods in `/sdcard/BalatroMods/`, then press the module's Action button in
the root manager or reboot. The module copies them into the official app's mod
folder with the app's owner and SELinux label (a root file manager does not):

```text
/data/user/0/com.playstack.balatro.android/files/save/ASET/Mods/
```

Lovely's log is in `Mods/lovely/log/` there, and `adb logcat -s BalatroPortrait`
shows whether it started. With an empty folder Lovely never runs.

## Mod folder structure

```text
Mods/
├── Steamodded/
│   ├── src/
│   ├── lovely/
│   └── ...
├── YourMod/
│   └── YourMod.lua
└── lovely/
    └── log/
```

## Troubleshooting

**"I can't see the Balatro app in Add storage."** Launch the game at least once
first. On Android 11+ mods are in `Documents/Balatro/game/save/Mods/`, so you
do not need the app folder at all. On Android 10 and older the app list is inside
the Android document picker's menu, not the Material Files sidebar. Pick the
right package: `com.unofficial.balatro` for the rootless builder,
`com.playstack.balatro.android` for the Zygisk app.

**"The app closes after the All files access screen."** Balatro needs all files
access to keep saves and mods in Documents. Open **Settings -> Apps -> Balatro ->
Permissions** and allow **All files access** (the label can differ slightly by
phone), then launch the app again.

**"Mods folder doesn't exist."** Launch the game once after installing. The
rootless builder creates `Documents/Balatro/game/save/Mods/` on Android 11+
(or `files/save/game/Mods/` on Android 10 and older).

**"Game crashes after adding mods."** Not every PC mod works on Android.
Shader-heavy mods can crash; remove the mod's `resources/shaders/` folder if it
ships desktop shaders. Check `Mods/lovely/log/` for Lovely logs
(`Documents/Balatro/game/save/Mods/lovely/log/` on Android 11+).

**"Mod doesn't load / game runs vanilla."** Make sure the mod folder is directly
inside `Mods/`, not nested one level deeper, and that you are on the rootless
builder path.

## Notes

- `build.py` always uses the Lovely base APK for Android.
- iOS builds are vanilla; Lovely is Android-only.
- The Zygisk path keeps the official install intact and is documented separately
  from the rootless Lovely APK path.
