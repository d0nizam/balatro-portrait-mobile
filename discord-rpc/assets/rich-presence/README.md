# Discord Rich Presence artwork

These are 1024x1024 PNG assets for the Discord Rich Presence card.
`balatro_logo.png` is composed from the Balatro title logo texture shipped in
the player's own copy of the game (`resources/textures/2x/balatro.png`) on a
felt background; the four small `icon_*` images are original artwork made for
this mod. The mod references them by asset key; Discord resolves those keys
from the application's **Rich Presence → Art Assets** page.

Upload them once to the Discord application used by the mod
(`1584301502133051394`, or whichever Application ID the maintainer bundles)
with these exact names:

| File | Asset key | Shown as |
| --- | --- | --- |
| `balatro_logo.png` | `balatro_logo` | Large image (tooltip: app name) |
| `icon_joker.png` | `icon_joker` | Small image during a normal run |
| `icon_daily.png` | `icon_daily` | Small image during the Daily Challenge |
| `icon_win.png` | `icon_win` | Small image on victory |
| `icon_lose.png` | `icon_lose` | Small image on defeat |

Discord lowercases asset keys automatically. Uploading assets does not require
changing the code: the native bridge sends `discordpp::ActivityAssets` with
`balatro_logo` as the large image and the state-dependent `icon_*` key as the
small image, plus hover tooltips. If the keys have not been uploaded yet,
Discord simply shows no artwork while text/timestamps still work.

The same keys can alternatively be served as external image URLs if the files
are hosted publicly, but uploading them to the Developer Portal is recommended
for stability and caching.
