# iPhone and iPad

Experimental: the game out of the IPA is played by a bot on the screens of an iPhone SE, 15 and
15 Pro Max, with their notch and home indicator and with LuaJIT as an iPhone runs it, but not on
a real iPhone yet. If you try it, please tell us how it went, working or not, with the report from
**Options → Diagnostics**: [Issues](https://github.com/d0nizam/balatro-portrait-mobile/issues).

## Making the IPA

In the [PC launcher](../README.md#on-a-computer) pick **iPhone**, then **Make the IPA**. From the
source:

```sh
python build.py --ios --skip-apk
```

It needs no Mac and no Xcode. The build takes a ready LÖVE app without a game in it
([Lovely Mobile Maker](https://lmm.shorty.systems/)'s, which has the mod loader), puts in the
portrait game made from your copy of Balatro, and locks it upright.
`--ios-vanilla` takes [balatro-apk-maker](https://github.com/blake502/balatro-apk-maker)'s plain
one instead, without mods.

The IPA is not signed. The tool that installs it signs it with your Apple ID.

## Installing it

**Sideloadly** (Windows, macOS)

1. Install [Sideloadly](https://sideloadly.io/) and connect the iPhone.
2. Drop `Balatro.ipa` on it, enter your Apple ID and press **Start**.
3. On the iPhone: **Settings → General → VPN & Device Management** → trust your certificate. On
   iOS 16 and newer also turn on **Settings → Privacy & Security → Developer Mode**.

**AltStore** (Windows, macOS): install [AltServer](https://altstore.io/) on the computer and
AltStore on the iPhone, then **My Apps → + → Balatro.ipa**.

With a free Apple ID an app runs for 7 days and has to be signed again: install it once more, or
let AltStore do it by itself. The save stays as long as you do not delete the app. A paid
developer account makes it a year.

## Mods and saves

**Files → On My iPhone → Balatro → game** has the saves, and `Mods` in it the mods. Steamodded from
the launcher puts itself there on the first start and is on from the second.

## What is not known yet

- **Notch and home indicator.** The game reads both from the iPhone. `safe_area_extra_ios` and
  `safe_area_bottom_extra_ios` in `src/portrait_config.lua` add more room.
- **120 Hz.** The IPA asks for it (`CADisableMinimumFrameDurationOnPhone`), and the one report
  there is still read 60. Options → Diagnostics shows what the iPhone gives.
- **Vibration** may do nothing.
- **The CRT effect** on Apple's graphics. If something looks wrong, make the IPA with it off.

## When something goes wrong

**"Unable to install", or a signing error.** A free Apple ID holds 3 such apps at a time and about
10 a week. Remove one, or wait.

**It closes at the start.** Remove the mods from `game/Mods` and try again. If it still does, send
us the iPhone's model and iOS version.
