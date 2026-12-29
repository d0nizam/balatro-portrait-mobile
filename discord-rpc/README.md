# Discord Rich Presence

Your run in your Discord status: ante, blind, score, money, hands, Jokers, deck and time, in any
of the game's languages and in Bulgarian. No Steamodded needed.

It is in the launcher app and in every APK that `build.py` or the PC launcher makes.
There is nothing to download or to set up:

1. Have the Discord app on the phone, signed in.
2. In the game: **Options → Settings → Discord → Show in Discord**.

It is off until you turn it on, and each part of the status has its own switch. Discord allows
this for people of 13 and older, or more where the law of their country says so. What is sent and
where is in [PRIVACY.md](../PRIVACY.md).

When no status shows, **Options → Diagnostics** says why, in the line **Discord**.

## How it works

`src/portrait_discord.lua` reads the game and calls Discord's own library, the Discord Social
SDK, through its C interface. The library hands the status to the Discord app on the same phone.
There is no Discord password, user token or sign-in, and the Application ID
(`1584301502133051394`) is public.

`tools/discord_sdk.py` puts the library in the APK. Discord allows that as a part of an
application, and does not allow handing the SDK out by itself, so it is not in this repository: a
build takes the three files it needs out of the launcher of the latest release and checks their
SHA-256. When they cannot be had, the APK is built without Discord. `--no-discord` leaves it out.

**A new version of the SDK**: download it from the
[Discord Developer Portal](https://discord.com/developers/applications) (Discord Social SDK →
Downloads, for C++), put its `discord_partner_sdk.aar` in `balatro-mobile-maker/` and run
`python build.py --launcher`. Attach that launcher to the release; later ones take it from there.

**The pictures** are not in this repository. They are uploaded to the application the game uses
(`1584301502133051394`) in the [Developer Portal](https://discord.com/developers/applications/1584301502133051394/rich-presence/assets),
Rich Presence → Art Assets, under these names: `balatro_logo` (the large one), and the small ones
`icon_joker` (a run), `icon_daily` (the daily challenge), `icon_win` and `icon_lose`. The game sends
their ids, which are in `PICTURES` in `src/portrait_discord.lua`: a picture that is deleted and
uploaded again gets a new one. The ids can be read at
<https://discord.com/api/v9/oauth2/applications/1584301502133051394/assets>. One that is not there
is replaced by the joker.
