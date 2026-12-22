# Android side

What `build.py` adds to the Lovely base APK, beside the game.

| Class (`java/org/love2d/android/`) | |
|---|---|
| `PortraitStorageGate` | what the app icon opens: settles where saves live, then the launcher or the game |
| `PortraitExternalStorage` | the rules for that: which folder, when to ask, moving and linking |
| `PortraitLauncher` | the launcher's screen, in an APK built with `--launcher` |
| `PortraitInstaller` | makes the portrait game from the player's copy; Steamodded; save import |
| `PortraitZip`, `PortraitPatch`, `PortraitFiles` | reading the game, applying `patches/`, writing files whole |
| `PortraitDiscord` | the launcher's Discord pack: getting it, checking it, putting it in place |
| `PortraitComponents` | makes an installed pack part of the app |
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

`GameActivity.onCreate` calls `PortraitExternalStorage.guard()`: the recents screen can
bring the game back without the gate, and when the access was taken away in between, the
gate has to speak first.

## The launcher

`python build.py --launcher` puts `tools/launcher_payload.py`'s output in the APK's
`assets/portrait` and `launcher/conf.lua` in place of the game. On the phone the installer
writes the whole portrait game to `files/save/portrait_launcher/game.love`; `conf.lua`
mounts it, and from there the game starts as in any other build. The launcher runs before
LÖVE and Lovely are loaded, so mods it puts in place are on from the first start.

It comes up when there is no game yet, when the APK or the Play copy it installed from has
changed, and otherwise not at all. An install that fails leaves the one before in place.

Holding the app icon offers the launcher any other time. It runs in a process of its own
and stops the game's before it opens the game, so what was changed there is in from the start.

## Discord in the launcher

Discord's SDK cannot be in an APK for everyone, and a phone cannot compile. So
`discord-rpc/tools/make_pack.py` does that part once, in Termux or on a PC, and leaves
`balatro-discord-pack.zip`: the SDK's classes in Android's format, its library and our
bridge. The launcher takes the pack itself or a `discord-sdk.env`; with the latter it looks
for the pack in the releases of the GitHub repository the file points to. The key in the
file goes to api.github.com alone and is not kept.

The parts go to `files/save/portrait_launcher/discord-1/`, read-only. On Android 10 and
newer the app has a say in where its classes come from
(`AppComponentFactory.instantiateClassLoader`): `PortraitComponents` answers with the APK
and the pack together, so Discord's classes and libraries are found the way they are in an
APK built with `--discord-rpc`, and `src/portrait_discord.lua` needs to know nothing of it.
What went wrong is in Options → Diagnostics, in the line Discord.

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
