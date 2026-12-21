# Balatro Discord Rich Presence (Steamodded mod)

This folder is packaged by `build.py` into `Game.love` as `install_mods/BalatroDiscordRPC`.
It is the Lua/game-state side of the integration. It requires the companion
native payload `libbalatro_discord_rpc.so` to be packaged into the Android APK.

The mod deliberately does not contain any Discord user token, bot token,
OAuth client secret, desktop `discord-rpc` DLL, or network bridge. It calls the
native Discord Social SDK C++ wrapper through LuaJIT FFI.

The mod uses a bundled public Discord Application ID and works out of the box;
there is no Application ID field in the settings. The ID is not a password. The
presence language selector lists Game language plus every language in
`G.LANGUAGES` (built-in languages and languages registered by mods through
Steamodded) and defaults to following Balatro's active localization.
