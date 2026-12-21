# Balatro Discord Rich Presence (Steamodded mod)

This folder is packaged by `build.py` into `Game.love` as `install_mods/BalatroDiscordRPC`.
It is the Lua/game-state side of the integration. It requires the companion
native payload `libbalatro_discord_rpc.so` to be packaged into the Android APK.

The mod deliberately does not contain any Discord user token, bot token,
OAuth client secret, desktop `discord-rpc` DLL, or network bridge. It calls the
native Discord Social SDK C++ wrapper through LuaJIT FFI.

The mod ships with a default public Discord Application ID and works out of the
box; the Discord Application ID field in the mod's Steamodded settings is an
optional override (leave it blank to use the bundled default). The ID is not a
password. The default language mode follows Balatro's active localization and
therefore follows the active game language automatically.
