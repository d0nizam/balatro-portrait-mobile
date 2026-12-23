# Android side

What `build.py` adds to the Lovely base APK, beside the game.

| Class (`java/org/love2d/android/`) | |
|---|---|
| `PortraitStorageGate` | what the app icon opens: settles where saves live, then the launcher or the game |
| `PortraitExternalStorage` | the rules for that: which folder, when to ask, moving and linking |
| `PortraitLauncher` | the launcher's screen, in an APK built with `--launcher` |
| `PortraitInstaller` | makes the portrait game from the player's copy; Steamodded; save import |
| `PortraitZip`, `PortraitPatch`, `PortraitFiles` | reading the game, applying `patches/`, writing files whole |
| `PortraitDiscord` | hands the game's activity to Discord's SDK |
| `PortraitText` | every text, in English and Bulgarian |

## Saves and mods

```text
Documents/Balatro/game/save/    <- files/save/game
Documents/Balatro/ASET/Mods/    <- files/save/ASET/Mods
Documents/Balatro/backups/      a save that was replaced
```

LÖVE and Lovely keep their own paths inside the app. With access to all files those two
folders are symlinks into `Documents/Balatro`; without it they are plain folders, and the
game runs the same. `Documents/Balatro` has `ASET/Mods` in it because that is what
Balatro Mod Manager looks for in the folder it is given.

LÖVE lists `files/save` in the phone's file manager as a storage of its own. The gate
turns that off while everything is in Documents, and on again when it is not.

`GameActivity.onCreate` calls `PortraitExternalStorage.guard()`: the recents screen can
bring the game back without the gate, and when the access was taken away in between, the
gate has to speak first.

## The launcher

`python build.py --launcher` puts `tools/launcher_payload.py`'s output in the APK's
`assets/portrait` and the two files of `launcher/` in place of the game. On the phone the
installer writes the whole portrait game to `files/portrait_launcher/game.love`; `conf.lua`
mounts it, and from there the game starts as in any other build. The launcher runs before
LÖVE and Lovely are loaded, so mods it puts in place are on from the first start.

It comes up when there is no game yet, when the APK or the Play copy it installed from has
changed, and otherwise not at all. An install that fails leaves the one before in place.

Holding the app icon offers the launcher any other time. It runs in a process of its own
and stops the game's before it opens the game, so what was changed there is in from the start.

## Discord

`tools/discord_sdk.py` puts Discord's library and its Java classes in the APK. The SDK asks for
the game's activity, which `GameActivity.onCreate` hands over; from there on the game talks to
the library itself (`src/portrait_discord.lua`). An SDK that does not work never stops the game:
what went wrong is in Options → Diagnostics, in the line Discord.

## Backup

Android's own backup holds 25 MB per app and drops everything past that, so `res/xml`
leaves out the mods and the launcher's game. Saves inside the app are backed up; those in
`Documents/Balatro` are outside its reach.

## After editing the Java

`build.py` only copies the smali in `src/smali`, so it needs no compiler, Termux included.
Whoever edits the Java writes it anew:

```sh
python android/compile.py --android-jar android.jar --r8 r8.jar
python tests/android_test.py      # the rules, and the installer against build.py
python tests/apk_patch_test.py    # the manifest, the hook and the backup rules
```
