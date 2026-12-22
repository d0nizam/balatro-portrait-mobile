package com.balatro.discordrpc;

import android.app.Activity;
import android.system.Os;
import android.util.Log;

import com.discord.socialsdk.DiscordSocialSdkInit;

/**
 * Called directly from GameActivity.onCreate by the APK injector.
 * This follows Discord's documented Android initialization point and avoids
 * relying on ActivityLifecycleCallbacks firing after onCreate has completed.
 */
public final class DiscordRpcBootstrap {
    private static final String TAG = "BalatroDiscordRPC";

    private DiscordRpcBootstrap() {}

    public static void onGameActivityCreate(Activity activity) {
        if (activity == null) {
            Log.e(TAG, "GameActivity was null; Discord SDK was not initialized.");
            return;
        }
        try {
            DiscordSocialSdkInit.setEngineActivity(activity);
            Log.i(TAG, "Discord Social SDK attached to GameActivity.");
        } catch (Throwable error) {
            // Presence is optional. A Discord SDK issue must never crash Balatro.
            Log.e(TAG, "Could not initialize Discord Social SDK for GameActivity.", error);
            try {
                // For Options > Diagnostics (src/portrait_discord.lua).
                Os.setenv("BALATRO_DISCORD_ERROR", String.valueOf(error), true);
            } catch (Exception ignored) {
                Log.e(TAG, "Could not pass the error on.", ignored);
            }
        }
    }
}
