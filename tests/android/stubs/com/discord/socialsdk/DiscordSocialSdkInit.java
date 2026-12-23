package com.discord.socialsdk;

import android.app.Activity;

public class DiscordSocialSdkInit {
    public static Activity got;
    public static boolean broken;

    public static void setEngineActivity(Activity activity) {
        if (broken) throw new UnsatisfiedLinkError("no library");
        got = activity;
    }
}
