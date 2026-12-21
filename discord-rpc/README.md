# Balatro Discord RPC — native Android integration

Native Discord Rich Presence for the `balatro-portrait-mobile` Android build. It adds a Steamodded mod, an Android Discord Social SDK bootstrap, a C++ bridge, and an automatic pre-sign APK injection hook.

In this repository the integration is already wired in: the Lua mod is tracked under `src/install_mods/BalatroDiscordRPC/` (so `build.py` packages it into `Game.love`) and the optional hook is present in `build.py` before `_sign_apk(signer)`. The mod ships with a bundled public Discord Application ID (`1584301502133051394`) and works out of the box; the Application ID field in the mod settings is an optional override. End users do not need to create a Discord application or enter an ID. The only manual step for a builder is staging the proprietary Discord SDK and compiling the native bridge as described below. For older forks, `tools/install_into_fork.py /path/to/checkout` copies the same files and patches `build.py`. Desktop builds can use `prepare_discord.py`; Termux ARM64 users can run the integrated one-command pipeline:

```bash
bash discord-rpc/tools/termux-build.sh \
  --sdk "$HOME/storage/downloads/DiscordSocialSdk.zip" \
  --reference-apk "$HOME/storage/downloads/balatro-portrait-mobile.apk" \
  -- --steamodded
```

The Termux path uses Termux-packaged CMake/Ninja/JDK/D8/aapt2/APK signing tools, a Termux-hosted Android NDK r25c, and the official Google SDK platform `android.jar`. It preserves the upstream Balatro APK builder and uses its pre-sign hook. See [README_BG.md](README_BG.md), [docs/TERMUX_BUILD.md](docs/TERMUX_BUILD.md), and [docs/BUILD_INTEGRATION.md](docs/BUILD_INTEGRATION.md). The proprietary Discord AAR and compiled SDK binaries are intentionally not included; without them the default `BALATRO_DISCORD_RPC=auto` build skips the injection and stays a normal upstream build.

SDK inputs accepted by the tools: a local official SDK ZIP, an extracted folder, or a bare `discord_partner_sdk.aar` (Termux auto-detects common files in `~/storage/downloads/`). For a maintainer's own build or CI, keep the SDK in a **private** repository or private release asset and let the build fetch it ephemerally with `BALATRO_DISCORD_SDK_URL` + `BALATRO_DISCORD_SDK_TOKEN` (and optional `BALATRO_DISCORD_SDK_SHA256`), or the equivalent `--sdk-url` / `--sdk-sha256` flags. The token is read only from the environment, is never written to metadata or logs, and is dropped on cross-host redirects. Never commit the SDK to the public repository.
