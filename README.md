<div align="center">

# Balatro Portrait Mobile

**Balatro held upright, played with one thumb.**<br>
Android and iPhone · three layouts · Steamodded mods · all of the game's languages

[![Android](https://img.shields.io/badge/Android-balatro--launcher.apk-3ddc84?style=for-the-badge&logo=android&logoColor=white)](https://github.com/d0nizam/balatro-portrait-mobile/releases/latest/download/balatro-launcher.apk)
[![Windows](https://img.shields.io/badge/Windows-BalatroLauncher.exe-2b7de9?style=for-the-badge)](https://github.com/d0nizam/balatro-portrait-mobile/releases/latest/download/BalatroLauncher-windows.exe)
[![Linux](https://img.shields.io/badge/Linux-BalatroLauncher-54646d?style=for-the-badge)](https://github.com/d0nizam/balatro-portrait-mobile/releases/latest/download/BalatroLauncher-linux)

**[Install](#install) · [What you get](#what-you-get) · [Mods](#mods) · [Saves](#saves) · [Discord](#discord) · [Questions](#questions) · [For developers](#for-developers)**

<table>
  <tr>
    <td align="center"><img src="docs/images/one_thumb.gif" width="230" alt="One-Thumb: picking a pair and playing it"/></td>
    <td align="center"><img src="docs/images/focus.gif" width="230" alt="Focus: picking a pair and playing it"/></td>
    <td align="center"><img src="docs/images/classic.gif" width="230" alt="Classic: picking a pair and playing it"/></td>
  </tr>
  <tr>
    <td align="center"><b>One-Thumb</b><br><sub>everything under your thumb</sub></td>
    <td align="center"><b>Focus</b><br><sub>one HUD, read top to bottom</sub></td>
    <td align="center"><b>Classic</b><br><sub>the first portrait layout</sub></td>
  </tr>
</table>

</div>

## Install

You need your own copy of Balatro, from Steam or Google Play. The game is not ours to hand
out, so nothing here has it inside: the two launchers make the portrait game from your copy.
No root, no commands.

| Your phone | You need | Go to |
|---|---|---|
| **Android** | Balatro from Google Play on it, or `Balatro.exe` copied to it | [On the phone](#android) |
| **Android**, and you would rather use a computer | Balatro on Steam | [On a computer](#on-a-computer) |
| **iPhone** or iPad | Balatro on Steam and a computer | [On a computer](#on-a-computer), then [iPhone](#iphone) |

<div align="center">
<img src="docs/images/launchers.png" width="760" alt="The launcher on an Android phone and the one on a computer, with the same options"/>
</div>

### Android

1. Download [`balatro-launcher.apk`](https://github.com/d0nizam/balatro-portrait-mobile/releases/latest/download/balatro-launcher.apk) and open it.
2. Say where your saves should live: in `Documents/Balatro`, where you can reach them, or inside the app.
3. Tap **Install**. The game opens by itself.

The launcher finds Balatro from Google Play. With access to all files it also finds
`Balatro.exe` or `Balatro.love` anywhere on the phone; without it, choose the file yourself.
<sub>On a computer the file is in Steam → Balatro → Manage → Browse local files.</sub>

From then on the icon opens the game. To change an option, hold the icon and tap **Launcher**.
After an update of the launcher or of Balatro it does its work by itself and goes on into the game.

### On a computer

1. Download the launcher: [Windows](https://github.com/d0nizam/balatro-portrait-mobile/releases/latest/download/BalatroLauncher-windows.exe) · [Linux](https://github.com/d0nizam/balatro-portrait-mobile/releases/latest/download/BalatroLauncher-linux)
2. Pick **Android** or **iPhone**. It has already found Balatro in your Steam library.
3. **Make the APK** or **Make the IPA**. The folder with the finished file opens.

An APK you copy to the phone and open there. An IPA goes on as described [below](#iphone).

The first time it downloads its tools: about 250 MB for Android, 25 MB for iPhone. The
programs are not signed, so Windows says it does not know the publisher: **More info → Run anyway**.
On Linux allow the file to run first: `chmod +x BalatroLauncher-linux`. On a Mac the launcher
starts [with Python](#for-developers); nobody has tried it there yet.

### iPhone

An iPhone only takes apps signed with an Apple ID, and these two sign with yours, a free one too:

- [Sideloadly](https://sideloadly.io/) on Windows or macOS: connect the iPhone, drop `Balatro.ipa` on it, press Start.
- [AltStore](https://altstore.io/): **My Apps → + → Balatro.ipa**.

With a free Apple ID an app runs for 7 days and then has to be signed again; the save stays.

> [!NOTE]
> The iPhone version is experimental. The game out of the IPA is played by a bot on the
> screens of an iPhone SE and an iPhone 15, notch included, but nobody has reported on a real one yet.
> [More about it](docs/IOS.md).

## What you get

<table>
  <tr>
    <td align="center" width="50%"><img src="docs/images/switch.gif" width="230" alt="Switching layouts mid-hand"/><br><b>Three layouts, any time</b><br><sub>Options → Settings → Game → Layout, even mid-hand</sub></td>
    <td align="center" width="50%"><img src="docs/images/swipe.gif" width="230" alt="Swiping up to play and down to discard"/><br><b>Swipe to play</b><br><sub>up plays the hand, down discards it, beside the buttons or instead of them</sub></td>
  </tr>
</table>

- **Every screen fits.** Shop, packs, Collection, Run Info and the menus of mods stay on the screen, from small phones to tablets.
- **Landscape too**, on Android: Options → Settings → Graphics → Orientation. It is the game's own layout, as on a PC.
- **All 14 languages of the game** are readable, long German and Russian labels included.
- **Huge numbers fit**, up to naneinf, and so do 12-card hands and jokers past the limit.
- **Made to be read.** Options → Settings → Accessibility has a size for the menus, the descriptions, the buttons and the table, and **Readabletro**, a clearer font and sharper cards. With a large hand or many jokers, **Card Buttons** go from card to card, choose and move them.
- **Drag a card** to buy, use or sell it, or tap it and press its button. Settings → Game → Buy, Use and Sell.
- **Easy on the battery** when you want it: a frame rate of 60 or 30 in the Graphics settings.

What changed in each version: [CHANGELOG.md](CHANGELOG.md).

## Mods

[Steamodded](https://github.com/Steamodded/smods) and [Lovely](https://github.com/ethangreen-dev/lovely-injector)
are in both launchers and on at first. Put each mod's folder here and restart the game:

| | Folder |
|---|---|
| Android, with access to all files | `Documents/Balatro/ASET/Mods` |
| Android without it, and Android 10 and older | `ASET/Mods` of the Balatro app, with [Material Files](https://play.google.com/store/apps/details?id=me.zhanghai.android.files) |
| iPhone | Files → On My iPhone → Balatro → `game/Mods` |

[Balatro Mod Manager for Android](https://github.com/danitsdev/balatro-mod-manager-android)
downloads and updates them for you: point it at `Documents/Balatro`.

The launchers bring Steamodded 26.1223.0. Tried with it: JokerDisplay 2.0.8, Cartomancer 4.17.9,
Amulet 3.6.2, alone and with Cryptid 0.5.17d, Aura 0.604.2a, Pokermon 3.9.2, and All in Jest,
CardSleeves, Malverk and Handy together. Mods with many large pictures no longer run the phone out
of memory: a picture is read when a card first shows it.

> [!WARNING]
> **Paperback 0.9.0 closes the game with Steamodded 26.1223.0**, on a computer too, until it gets
> an update. With Steamodded 26.1002.0 it works: put that one in the mod folder yourself and the
> launcher leaves it alone.

More: [docs/MODDING.md](docs/MODDING.md).

## Saves

The portrait game is an app of its own, beside the official one, and starts with an empty
profile. Both launchers can bring your progress along, from Steam's save folder or from the
official app through Google Takeout. [How to do it](docs/SAVE_TRANSFER.md).

On Android your saves are plain files in `Documents/Balatro/game/save`. They stay when the app
is uninstalled, and a tool like Syncthing can keep them the same as on your computer. A save
never replaces another without asking, and the one you do not keep goes to `Documents/Balatro/backups`.

## Discord

**Options → Settings → Discord** shows your run in your Discord status: ante, blind, score,
Jokers, deck. Every part has its own switch, and it speaks any language the game knows, and
Bulgarian. It needs the Discord app on the phone, nothing else.

Android only, for age 13 and up, and off until you turn it on. What is sent and where:
[PRIVACY.md](PRIVACY.md).

## Questions

<details>
<summary><b>Is there an APK with the game in it?</b></summary>
<br>
No, and there will not be one: Balatro is a paid game and only its makers may give it out. The
APK and the IPA that you make have your copy inside, so keep them to yourself.
</details>

<details>
<summary><b>Do cloud saves and achievements work?</b></summary>
<br>
Unlocks inside the game do. Steam and Google Play are not connected to it, so their cloud
saves and achievements are not.
</details>

<details>
<summary><b>Does it send anything anywhere?</b></summary>
<br>
No. There is no account, no ads and no statistics. The Discord status is off until you turn it on.
</details>

<details>
<summary><b>Why are there two Balatros after an update?</b></summary>
<br>
Since 1.0.8-d0nizam.3 the app has a name of its own to Android, <code>com.d0nizam.balatro</code>, and
installs beside the older one. <a href="docs/SAVE_TRANSFER.md#from-version-108-d0nizam2-or-older">Take
your saves along</a>, then uninstall the old one.
</details>

<details>
<summary><b>Android says the package conflicts</b></summary>
<br>
The Balatro on the phone was signed with another key, as from an old build. Save your
progress (<a href="docs/SAVE_TRANSFER.md">how</a>), uninstall it and install again. Saves in
<code>Documents/Balatro</code> stay by themselves.
</details>

<details>
<summary><b>A black ellipse or a coloured sliver at the bottom</b></summary>
<br>
Put Options → Settings → Graphics → CRT at 0, and please tell us which phone it is.
</details>

<details>
<summary><b>Something is cut off or in the wrong place</b></summary>
<br>
<b>Options → Diagnostics → Copy to clipboard</b> has your screen's exact size. Send it with a
screenshot in an <a href="https://github.com/d0nizam/balatro-portrait-mobile/issues">issue</a>.
</details>

## For developers

Python 3.8 or newer on Windows, macOS or Linux does everything the launchers do:

```sh
git clone https://github.com/d0nizam/balatro-portrait-mobile.git
cd balatro-portrait-mobile
python launcher.py                      # the PC launcher from the source
python build.py --steamodded            # the APK, with questions in the terminal
python build.py --ios --skip-apk        # the IPA
python build.py --launcher              # the launcher APK, no game needed
python build.py --help                  # everything else
```

The game's code is not in this repository. `patches/` holds what changes in it, for Steam's copy
and for Google Play's, and `tools/patches.py` applies that to yours.

| | |
|---|---|
| [android/](android/README.md) | the launcher app: how it installs the game on the phone |
| [tools/headless/](tools/headless/README.md) | the real game played by a bot on 11 screen sizes, with mods, in every language |
| [discord-rpc/](discord-rpc/README.md) | the Discord status |
| `tests/` | what runs on every push |

## Credits

A fork of **[Balatro Portrait Mobile](https://github.com/LoreanXavier/balatro-portrait-mobile)** by
**LoreanXavier**, who made the portrait game and its three layouts. If you like them, you can
[support the author on Patreon](https://www.patreon.com/loreanxavier).

**LocalThunk** for Balatro · **LÖVE** for the engine ·
**[ethangreen-dev](https://github.com/ethangreen-dev)** for Lovely ·
**[WilsontheWolf](https://github.com/WilsontheWolf)** for Lovely Mobile Maker ·
**[The Steamodded contributors](https://github.com/Steamodded/smods)** for Steamodded, which the launchers bring (GPL-3.0) ·
**[bladeSk](https://github.com/bladeSk)** for Readabletro ·
**[The Sofia Sans Project Authors](https://github.com/lettersoup/Sofia-Sans)** for its letters in Bulgarian ·
**[blake502](https://github.com/blake502)** for the Balatro APK Maker ·
**KtourzaJeremy** for pull requests ·
[Balatro Overhaul](https://github.com/JupiterianSoul/Balatro-Overhaul) for the idea of a launcher on the phone ·
[Balatro Discord Rich Presence](https://www.nexusmods.com/balatro/mods/847) by **PredatedElk6**, which the
Discord status is modelled on: what it shows, the marks before the text and its small pictures

## License

An unofficial fan project, not made or endorsed by LocalThunk or Playstack. All rights to
Balatro belong to them. The code, the documentation and the changes for portrait are under the
[MIT License](LICENSE), with a note on its scope there.

AI coding tools were used in developing and testing this project.
