# Balatro Discord RPC — native Android integration

Native Discord Rich Presence for the `balatro-portrait-mobile` Android build. It adds a Steamodded mod, an Android Discord Social SDK bootstrap, a C++ bridge, and an automatic pre-sign APK injection hook.

In this repository the integration is already wired in: the Lua mod is tracked under `src/install_mods/BalatroDiscordRPC/` (so `build.py` packages it into `Game.love`) and the optional hook is present in `build.py` before `_sign_apk(signer)`. The mod ships with a bundled public Discord Application ID (`1584301502133051394`) and works out of the box; there is no Application ID field in the settings. End users do not need to create a Discord application or enter an ID. The presence language selector lists Game language plus every language in `G.LANGUAGES` (built-in languages and languages registered by mods through Steamodded, e.g. BalatroBulgarian). The only manual step for a builder is staging the proprietary Discord SDK and compiling the native bridge as described below. For older forks, `tools/install_into_fork.py /path/to/checkout` copies the same files and patches `build.py`. Desktop builds can use `prepare_discord.py`; Termux ARM64 users can run the integrated one-command pipeline:

```bash
bash discord-rpc/tools/termux-build.sh \
  --sdk "$HOME/storage/downloads/DiscordSocialSdk.zip" \
  --reference-apk "$HOME/storage/downloads/balatro-portrait-mobile.apk" \
  -- --steamodded
```

The Termux path uses Termux-packaged CMake/Ninja/JDK/D8/aapt2/APK signing tools, a Termux-hosted Android NDK r25c, and the official Google SDK platform `android.jar`. It preserves the upstream Balatro APK builder and uses its pre-sign hook. See [README_BG.md](README_BG.md), [docs/TERMUX_BUILD.md](docs/TERMUX_BUILD.md), and [docs/BUILD_INTEGRATION.md](docs/BUILD_INTEGRATION.md). The proprietary Discord AAR and compiled SDK binaries are intentionally not included; without them the default `BALATRO_DISCORD_RPC=auto` build skips the injection and stays a normal upstream build.

Rich Presence artwork: the native bridge sends `discordpp::ActivityAssets` with `balatro_logo` as the large image and `icon_joker`/`icon_daily`/`icon_win`/`icon_lose` as the state-dependent small image. The 1024x1024 PNGs for upload live in `discord-rpc/assets/rich-presence/` (the large `balatro_logo.png` is composed from the game's own `resources/textures/2x/balatro.png` logo; the small icons are original) (upload them once under Rich Presence -> Art Assets with those exact keys).

The normal build now asks a single question: **`Add Discord Rich Presence? [y/N]`** (`termux-build.sh` and interactive `build.py`). Answer `n` to exclude the mod and skip injection; answer `y` and `auto_setup.py` automatically locates the SDK, prepares the native bridge and injects it — no extra flags are needed.

SDK discovery order: `BALATRO_DISCORD_SDK_ZIP` → `BALATRO_DISCORD_SDK_URL` (private artifact) → files in `~/storage/downloads/` (`DiscordSocialSdk*.zip`, `*.aar`) → already staged AAR. Put private settings once in `~/.discord-sdk-env`, `discord-rpc/sdk.env`, `discord-sdk.env` in the repo root, or `~/storage/downloads/discord-sdk.env` (all gitignored; see `discord-rpc/sdk.env.example`) and the scripts load them automatically; explicit environment variables win. Inputs can be a local official SDK ZIP, an extracted folder, or a bare `discord_partner_sdk.aar`. For a maintainer's own build or CI, keep the SDK in a **private** repository or private release asset and let the build fetch it ephemerally with `BALATRO_DISCORD_SDK_URL` + `BALATRO_DISCORD_SDK_TOKEN` (and optional `BALATRO_DISCORD_SDK_SHA256`), or the equivalent `--sdk-url` / `--sdk-sha256` flags. The token is read only from the environment, is never written to metadata or logs, and is dropped on cross-host redirects. Never commit the SDK to the public repository.
