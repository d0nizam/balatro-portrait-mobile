# Bringing Your Save Across

The portrait build is a separate app (`com.d0nizam.balatro`), so it starts
with an empty save. You can carry your unlocks and progression over from either:

- **Desktop Balatro** (Steam/standalone): the save folder, e.g. `%APPDATA%\Balatro`
  on Windows.
- **The official Play Store app**, exported with **Google Takeout** (no root, no
  Shizuku), since that build backs its save up to Google Play Games Services.

> **What transfers:** unlocks, stats, money, stake/deck progression (`profile.jkr`
> and `meta.jkr`). An in-progress run is not carried over.

> **Check the export before you build.** Takeout hands over the last snapshot
> Play Games holds, not the save on your phone, and the two saved games are
> written separately. `1-meta.jkr` can carry today's date while `1-profile.jkr`
> next to it is months old, which shows up as unlocks that look right and stats
> that do not. Open the zip and compare the file dates under
> `Google Play Games Services/Games/Balatro/Saved Games/` first. If the profile
> one is stale, no amount of re-exporting will refresh it, and what is left is a
> file level copy (root). Reported by a player before the 1.0.0 reboot.

## From version 1.0.8-d0nizam.2 or older

Those were called `com.unofficial.balatro`, so the new version installs as a second Balatro.
Nothing has to be copied if the saves and mods are in `Documents/Balatro`:

1. Open the **old** app once. If it never got access to all files, give it: Settings -> Apps ->
   Balatro -> Permissions, then open it again. It moves its saves and mods to `Documents/Balatro`.
2. Install the new version and choose **Allow access** on its first start. It finds them there.
3. Uninstall the old app. What is in `Documents/Balatro` stays.

On Android 10 and older there is no such folder: copy the `game` folder from the old app's storage to
the new one's, as in the manual route below, before you uninstall the old app.

## Easiest: bake it into the build

`build.py` can fold a save straight into the APK. On the first launch it drops
the save into an empty profile, so there's nothing to copy by hand.

```sh
# Desktop save folder (Windows shown; point at your own Balatro save folder)
python build.py --import-save "%APPDATA%\Balatro"

# Or a Google Takeout export from the official app
python build.py --import-save takeout-XXXXXXXX-001.zip
```

Run without the flag and the build asks anyway (it offers your detected desktop
save). Install the APK, launch it, and your progress is on profile 1.

It only fills an **empty** profile, so it never overwrites a save you already
have on the device.

## Manual route (already built, or no rebuild)

If you'd rather not rebuild, convert the save and drop the files in yourself.

**1. Get the `.jkr` files.** From a Takeout export:

```sh
python tools/import_save.py takeout-XXXXXXXX-001.zip
```

This writes `balatro-save-import/game/<slot>/meta.jkr` and `profile.jkr` (the
leading number on a `1-meta.jkr` snapshot is the profile slot). By hand, just
rename `Saved Games/1-meta.jkr/Data.bin` to `meta.jkr` and the profile one to
`profile.jkr`. A desktop save already has plain `1/meta.jkr`, `1/profile.jkr`.

**2. Drop them into the portrait app's save folder under `<slot>/`.**

The launcher app does this for you: **Choose a save** takes a Takeout zip, or a zip of
your Steam save folder. The save that was there goes to `backups`. By hand, with access to
all files:

1. Launch the portrait app once, then close it.
2. Open `Documents/Balatro/game/save/` in any file manager.
3. Open `1/` (create the `1` folder if needed) and paste the two `.jkr` files.

Without that access, or on Android 10 and older (Material Files / SAF):

1. Launch the portrait app once so the save folders exist, then close it.
2. Install [Material Files](https://play.google.com/store/apps/details?id=me.zhanghai.android.files).
3. Menu -> **Add storage...** -> **External storage** -> pick the **Balatro** app
   -> **Use this folder**.
4. Open `game/1/` (create the `1` folder if needed) and paste the two `.jkr` files.

Root, when saves are inside the app:

```text
/data/user/0/com.d0nizam.balatro/files/save/game/1/
```

Fix ownership/labels so the app can read the files (match
the surrounding files, e.g. `chown -R u0_aNNN:u0_aNNN` and `restorecon`).

**3.** Launch and load profile 1. Your unlocks and progression should be there.

## Before you uninstall

Saves and mods in `Documents/Balatro` stay when the portrait app is uninstalled, and the
next install finds them. Android's cloud backup does not cover that folder.

Saves inside the app go with it. To keep them, open the app's storage as in step 2 above, copy the `game` folder
somewhere else, such as `Download`, and put it back the same way after
installing again.

> Mods live in `ASET/Mods/`, saves in `game/save/<slot>/` (`game/<slot>/` inside the
> app). Different folders, don't mix them. See [MODDING.md](MODDING.md) for the mod side.

The Takeout route was documented by the community in
an issue before the 1.0.0 reboot.
