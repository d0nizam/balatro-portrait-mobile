# Mod Support

Balatro Portrait Mobile has two Android paths. They use different package names,
so their mod folders are different.

## Path A: Rootless APK builder

The normal path for most players.

- Package name: `com.unofficial.balatro`
- Mod runtime: Lovely is always embedded in Android builds
- Root: not required
- With access to all files (Android 11 and newer), saves and mods are in shared storage:
  - Mods: `Documents/Balatro/ASET/Mods/`
  - Saves: `Documents/Balatro/game/save/`
- Without it, and on Android 10 and older, they are inside the app:
  - Mods: `/data/user/0/com.unofficial.balatro/files/save/ASET/Mods/`
  - Saves: `/data/user/0/com.unofficial.balatro/files/save/game/`

### Access to all files

On Android 11 and newer the first start asks where saves and mods should live. **Allow
access** puts them in `Documents/Balatro`, where any file manager reaches them and where
they stay when the app is uninstalled. **Play without it** keeps them inside the app, and
the game works the same. Allow it later in Settings -> Apps -> Balatro -> Permissions, and
the next start moves everything across.

With a save in both places the app asks which one to keep. The other goes to
`Documents/Balatro/backups/`; the two are never mixed. If the access is taken away later,
the app says so and can go on with a separate save until you give it back.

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
active. The [launcher app](../README.md#-launcher-app-on-the-phone) puts it in place
before the game starts, so there it is on right away. A Steamodded you already have in
the mod folder is left alone.

Mods that an earlier build kept beside the saves, in `game/Mods/` or
`Documents/Balatro/game/save/Mods/`, move to `ASET/Mods/` by themselves on the first
launch and load from the second.

### Install mods with Balatro Mod Manager

[Balatro Mod Manager for Android](https://github.com/danitsdev/balatro-mod-manager-android)
installs, updates and removes mods from Thunderstore on the phone. Open the game
once, then in the manager pick the folder with `ASET` in it: `Documents/Balatro`, or the
Balatro app's own folder when mods are inside the app.

### Install mods without root

1. Install the app and launch it once.
2. With access to all files, open `Documents/Balatro/ASET/Mods/` in any file manager.
3. Copy mod folders there.
4. Restart Balatro.

When mods are inside the app, use [Material Files](https://play.google.com/store/apps/details?id=me.zhanghai.android.files):
**Add storage...** -> **External storage** -> pick the **Balatro** app -> **Use this
folder**, then open `ASET/Mods/`.

### Install mods with root

When mods are inside the app, copy mod folders to:

```text
/data/user/0/com.unofficial.balatro/files/save/ASET/Mods/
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
first. With access to all files mods are in `Documents/Balatro/ASET/Mods/`, and you do
not need the app's folder at all. Otherwise the app list is inside the Android document
picker's menu, not the Material Files sidebar. Pick the
right package: `com.unofficial.balatro` for the rootless builder,
`com.playstack.balatro.android` for the Zygisk app.

**"Mods folder doesn't exist."** Launch the game once after installing. The
app creates `ASET/Mods/` on the first run.

**"Game crashes after adding mods."** Not every PC mod works on Android.
Shader-heavy mods can crash; remove the mod's `resources/shaders/` folder if it
ships desktop shaders. Check `ASET/Mods/lovely/log/` for Lovely logs.

**"Mod doesn't load / game runs vanilla."** Make sure the mod folder is directly
inside `ASET/Mods/`, not nested one level deeper, and that you are in the rootless
app.

## Notes

- `build.py` always uses the Lovely base APK for Android.
- The Zygisk path keeps the official install intact and is documented separately
  from the rootless Lovely APK path.
