package org.love2d.android;

import android.app.Activity;
import android.system.Os;

/**
 * The Java side of Discord Rich Presence. tools/discord_sdk.py puts Discord's SDK in the APK;
 * the game talks to its library directly (src/portrait_discord.lua) once the SDK has the
 * activity. An APK without the SDK runs the same code, and nothing happens.
 */
public final class PortraitDiscord {
    private static final String ENTRY = "com.discord.socialsdk.DiscordSocialSdkInit";

    private PortraitDiscord() {}

    static boolean isInside(ClassLoader app) {
        try {
            Class.forName(ENTRY, false, app);
            return true;
        } catch (ClassNotFoundException e) {
            return false;
        }
    }

    /** Called from GameActivity.onCreate, where Discord's SDK asks for the activity. It must never stop the game. */
    public static void attach(Activity game) {
        if (!isInside(game.getClassLoader())) return;
        try {
            Class.forName(ENTRY, true, game.getClassLoader()).getMethod("setEngineActivity", Activity.class).invoke(null, game);
        } catch (Throwable e) {
            PortraitExternalStorage.warn("discord", e);
            try {
                // For Options > Diagnostics (src/portrait_discord.lua).
                Os.setenv("BALATRO_DISCORD_ERROR", String.valueOf(e.getCause() != null ? e.getCause() : e), true);
            } catch (Exception none) {
                PortraitExternalStorage.warn("discord", none);
            }
        }
    }
}
