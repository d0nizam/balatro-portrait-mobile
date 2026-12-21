# Patch contents

- Steamodded Lua mod with game-state monitoring and localization-aware presence text (active game language or any G.LANGUAGES entry, including mod-added languages).
- Native C++ bridge for Discord Social SDK.
- Java bootstrap invoked from `GameActivity.onCreate()`.
- SDK staging and SHA-256 validation.
- Termux ARM64 setup: Termux packages with OpenJDK 17/21 fallback, community Termux-hosted NDK r25c, official Google Android platform archive (`android.jar` only), CMake/Ninja and Termux D8.
- Single-command Termux wrapper that stages the SDK, builds native libraries, and delegates to the original upstream `termux-build.sh` with its arguments preserved.
- Direct Google Android SDK platform fetch using repository metadata/checksum; no desktop SDK manager binaries are executed in Termux.
- APK injector, DEX appender, and automatic `build.py` hook installer.
- Pre-sign orchestration: decode → manifest/Activity/native injection → apktool rebuild → DEX append → ZIP/payload validation → atomic replacement.
- Unit/fixture tests for Lua status, SDK staging, Activity smali insertion, build.py patch idempotence, clean SDK-absent fallback, and installer wiring.

The official `discord_partner_sdk.aar` and compiled SDK binaries are not included. In this repository the Lua mod is tracked under `src/install_mods/BalatroDiscordRPC/` and the hook is already present in `build.py`; for older forks the installer copies the same files and creates a backup of the original upstream `build.py`.

Termux-specific setup is documented in `docs/TERMUX_BUILD.md`. The setup script validates that the NDK host compiler runs on Termux ARM64 and requires the selected NDK C++ runtime to match the supplied base APK byte-for-byte before injection.
