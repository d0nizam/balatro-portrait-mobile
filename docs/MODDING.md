# Mod Support

Lovely is in every build, and no root is needed. Most mods also need Steamodded, which
both launchers put in unless it is turned off.

- Package name: `com.unofficial.balatro`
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

### Another version of Steamodded

The launchers bring the release this project is tested with. `build.py` takes any:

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
picker's menu, not the Material Files sidebar.

**"Mods folder doesn't exist."** Launch the game once after installing. The
app creates `ASET/Mods/` on the first run.

**"Game crashes after adding mods."** Not every PC mod works on Android.
Shader-heavy mods can crash; remove the mod's `resources/shaders/` folder if it
ships desktop shaders. Check `ASET/Mods/lovely/log/` for Lovely logs.

**"Mod doesn't load / game runs vanilla."** Make sure the mod folder is directly
inside `ASET/Mods/`, not nested one level deeper, and that you are not in the official app.
