# Discord Rich Presence

Your run in your Discord status: ante, blind, score, money, hands, Jokers, deck and time, set up
in **Options → Settings → Discord**, in any of the game's languages and in Bulgarian. No
Steamodded needed. The Discord app has to be on the phone, signed in.

## Turning it on

It needs one file, the Discord Social SDK, which only Discord gives out. It is free, and you
get it once:

1. Open the [Discord Developer Portal](https://discord.com/developers/applications) and sign in.
2. **New Application**: any name will do.
3. In it, **Discord Social SDK → Getting Started**: fill in the form and press **Submit**.
4. Then **Downloads**: the newest version, for **C++**. Leave the file in Downloads.

| How you play | What comes next |
|---|---|
| **Launcher app** | Hold the Balatro icon → **Launcher**. It has the same steps, finds the file and turns Discord on. Android 10 or newer. |
| **PC launcher** | The Discord box is there once the file is in Downloads. |
| **Termux** | `bash termux-build.sh`, and answer `y` about Discord. |
| **Python** | `python build.py --discord-rpc` |

The file can be Discord's whole zip or the `discord_partner_sdk.aar` out of it. Nothing is
compiled, and neither the Android SDK nor the NDK is needed.

A `discord-sdk.env` ([example](sdk.env.example)) does as well: the address of your own private
copy, a key to read it and its SHA-256. The key is sent to that address alone, and the
launcher does not keep it. The SDK is Discord's: keep it private, and an APK built with
`--discord-rpc` too.

## How it works

`src/portrait_discord.lua` reads the game and calls Discord's library through its C interface.
The launcher takes the library for the phone out of the SDK and turns its Java classes into
Android's format ([android/README.md](../android/README.md)); `tools/discord_sdk.py` does the
same for a build. There is no Discord password, user token or sign-in, and the Application ID
(`1584301502133051394`) is public. Without the SDK there is no tab and nothing is sent.

When no status shows, **Options → Diagnostics** says why, in the line **Discord**. The pictures
are in [`assets/rich-presence`](assets/rich-presence/README.md).
