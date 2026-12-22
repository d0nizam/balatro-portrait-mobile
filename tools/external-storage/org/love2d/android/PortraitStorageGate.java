package org.love2d.android;

import android.app.Activity;
import android.content.Intent;
import android.net.Uri;
import android.os.Bundle;
import android.os.Handler;
import android.os.Looper;
import android.util.Log;
import android.widget.Toast;

/**
 * Launcher activity. On Android 11+ it asks for all-files access, prepares the
 * Documents/Balatro/game/save folder on a background thread, and then starts
 * GameActivity. On older Android (or when access is already granted and set up)
 * it goes straight to the game.
 *
 * This file is compiled to smali (see tools/external-storage/README.md) and the
 * generated smali is what build.py injects into the APK.
 */
public class PortraitStorageGate extends Activity implements Runnable {
    private static final String TAG = "BalatroPortrait";

    private Handler handler;
    private volatile boolean working;
    private boolean paused;
    private boolean resumed;
    private boolean launched;

    @Override
    protected void onCreate(Bundle savedInstanceState) {
        super.onCreate(savedInstanceState);
        handler = new Handler(Looper.getMainLooper());
        if (PortraitExternalStorage.isReady(this)) {
            launch();
        } else if (PortraitExternalStorage.hasPermission()
                || !PortraitExternalStorage.isSupported()) {
            begin();
        } else {
            openSettings();
        }
    }

    private void openSettings() {
        Toast.makeText(this,
                "Allow all files access so saves and mods can be stored in Documents/Balatro",
                Toast.LENGTH_LONG).show();
        try {
            Intent intent = new Intent("android.settings.MANAGE_APP_ALL_FILES_ACCESS_PERMISSION");
            intent.setData(Uri.parse("package:" + getPackageName()));
            startActivity(intent);
            return;
        } catch (Throwable ignored) {}
        try {
            startActivity(new Intent("android.settings.MANAGE_ALL_FILES_ACCESS_PERMISSION"));
        } catch (Throwable t) {
            Toast.makeText(this,
                    "Open Settings > Apps > Balatro > Permissions and allow all files access",
                    Toast.LENGTH_LONG).show();
            finish();
        }
    }

    @Override
    protected void onResume() {
        super.onResume();
        resumed = true;
        if (launched || working) return;
        if (!paused) return;
        if (PortraitExternalStorage.isReady(this)) {
            launch();
        } else if (PortraitExternalStorage.hasPermission()
                || !PortraitExternalStorage.isSupported()) {
            begin();
        } else {
            Toast.makeText(this,
                    "All files access is required. Grant it in Settings > Apps > Balatro > Permissions.",
                    Toast.LENGTH_LONG).show();
            finish();
        }
    }

    @Override
    protected void onPause() {
        super.onPause();
        resumed = false;
        paused = true;
    }

    private void begin() {
        if (working || launched) return;
        working = true;
        Toast.makeText(this, "Preparing saves and mods...", Toast.LENGTH_SHORT).show();
        new Thread(this).start();
    }

    private void launch() {
        if (launched) return;
        launched = true;
        try {
            startActivity(new Intent().setClassName(this, "org.love2d.android.GameActivity"));
        } catch (Throwable t) {
            Log.w(TAG, "could not start game", t);
        } finally {
            finish();
        }
    }

    @Override
    public void run() {
        if (working) {
            try {
                PortraitExternalStorage.ensure(getApplicationContext());
            } catch (Throwable t) {
                Log.w(TAG, "external storage setup failed", t);
            }
            working = false;
            if (resumed) handler.post(this);
        } else {
            launch();
        }
    }
}
