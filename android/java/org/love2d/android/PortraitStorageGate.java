package org.love2d.android;

import android.app.Activity;
import android.app.AlertDialog;
import android.content.ComponentName;
import android.content.DialogInterface;
import android.content.Intent;
import android.content.pm.PackageManager;
import android.net.Uri;
import android.os.Bundle;
import android.os.Handler;
import android.os.Looper;
import android.text.format.DateUtils;
import android.widget.Toast;

import java.io.IOException;

/**
 * What the app icon opens. It settles where saves and mods live (PortraitExternalStorage),
 * then opens the launcher, when this APK is one and has something to install, or the game.
 */
public class PortraitStorageGate extends Activity {
    /** In the intent that holding the app icon sends: open the launcher, not the game. */
    static final String LAUNCHER = "portrait_launcher";
    /** From the launcher: straight to where Android gives access to all files. */
    static final String ALLOW_FILES = "allow_files";

    private static final int ALLOW = 0;
    private static final int PLAY_PRIVATE = 1;
    private static final int KEEP_PHONE = 2;
    private static final int KEEP_DOCUMENTS = 3;

    private final Handler handler = new Handler(Looper.getMainLooper());
    private boolean toSettings;
    private boolean inSettings;
    private boolean started;
    /** Something of the player's could not be put in its place. */
    private boolean left;

    @Override
    protected void onCreate(Bundle state) {
        super.onCreate(state);
        try {
            PortraitExternalStorage.adopt(this);
        } catch (IOException e) {
            left = true;
            failed(e);
        }
        // Made again after the settings, it goes on from there.
        toSettings = state == null && getIntent().getBooleanExtra(ALLOW_FILES, false);
        if (!toSettings) next();
    }

    @Override
    protected void onResume() {
        super.onResume();
        if (toSettings) {
            toSettings = false;
            openSettings();
            return;
        }
        if (!inSettings) return;
        inSettings = false;
        next();
    }

    private void next() {
        int state = PortraitExternalStorage.state(this);
        if (state == PortraitExternalStorage.READY) {
            open();
        } else if (state == PortraitExternalStorage.ASK) {
            ask(PortraitText.STORAGE_TITLE, PortraitText.STORAGE_ASK.get()
                            + (PortraitLauncher.wanted(this, true) ? "\n\n" + PortraitText.STORAGE_FINDS.get() : ""),
                    PortraitText.ALLOW, ALLOW, PortraitText.PLAY_WITHOUT, PLAY_PRIVATE);
        } else if (state == PortraitExternalStorage.LOST) {
            ask(PortraitText.LOST_TITLE, PortraitText.LOST.get(),
                    PortraitText.ALLOW, ALLOW, PortraitText.PLAY_WITHOUT, PLAY_PRIVATE);
        } else if (state == PortraitExternalStorage.TWO_SAVES) {
            ask(PortraitText.TWO_SAVES_TITLE, PortraitText.TWO_SAVES.get(
                            when(PortraitExternalStorage.lastPlayedInDocuments()),
                            when(PortraitExternalStorage.lastPlayedHere(this))),
                    PortraitText.KEEP_DOCUMENTS, KEEP_DOCUMENTS, PortraitText.KEEP_PHONE, KEEP_PHONE);
        } else {
            move(true);
        }
    }

    private CharSequence when(long time) {
        return DateUtils.formatDateTime(this, time,
                DateUtils.FORMAT_SHOW_DATE | DateUtils.FORMAT_SHOW_YEAR | DateUtils.FORMAT_SHOW_TIME);
    }

    private void ask(PortraitText title, String message, PortraitText yes, int onYes, PortraitText no, int onNo) {
        new AlertDialog.Builder(this, android.R.style.Theme_Material_Dialog_Alert)
                .setTitle(title.get()).setMessage(message).setCancelable(false)
                .setPositiveButton(yes.get(), new Choice(onYes))
                .setNegativeButton(no.get(), new Choice(onNo))
                .show();
    }

    private final class Choice implements DialogInterface.OnClickListener {
        private final int choice;

        Choice(int choice) { this.choice = choice; }

        @Override
        public void onClick(DialogInterface dialog, int which) {
            if (choice == ALLOW) openSettings();
            else if (choice == PLAY_PRIVATE) stayPrivate();
            else move(choice == KEEP_PHONE);
        }
    }

    private void openSettings() {
        inSettings = true;
        try {
            startActivity(new Intent("android.settings.MANAGE_APP_ALL_FILES_ACCESS_PERMISSION",
                    Uri.parse("package:" + getPackageName())));
        } catch (RuntimeException e) {
            try {
                startActivity(new Intent("android.settings.MANAGE_ALL_FILES_ACCESS_PERMISSION"));
            } catch (RuntimeException none) {
                inSettings = false;
                stayPrivate();
            }
        }
    }

    private void stayPrivate() {
        try {
            PortraitExternalStorage.stayPrivate(this);
        } catch (Exception e) {
            failed(e);
        }
        open();
    }

    private void move(final boolean useOwn) {
        Toast.makeText(this, PortraitText.MOVING.get(), Toast.LENGTH_SHORT).show();
        new Thread(new Runnable() {
            @Override
            public void run() {
                Exception error = null;
                try {
                    PortraitExternalStorage.move(getApplicationContext(), useOwn);
                } catch (Exception e) {
                    error = e;
                }
                final Exception result = error;
                handler.post(new Runnable() {
                    @Override
                    public void run() {
                        if (result != null) failed(result);
                        open();
                    }
                });
            }
        }).start();
    }

    private void failed(Exception error) {
        PortraitExternalStorage.warn("storage", error);
        Toast.makeText(this, PortraitText.MOVE_FAILED.get(error.getMessage()), Toast.LENGTH_LONG).show();
    }

    /**
     * LÖVE has the phone's file manager list files/save as a storage of its own. That is how a
     * player without access to Documents gets to saves and mods; with them in Documents it
     * would only be the same files a second time.
     */
    private void showOwnFolder(boolean show) {
        try {
            getPackageManager().setComponentEnabledSetting(new ComponentName(this, "org.love2d.android.LoveDocumentsProvider"),
                    show ? PackageManager.COMPONENT_ENABLED_STATE_DEFAULT : PackageManager.COMPONENT_ENABLED_STATE_DISABLED,
                    PackageManager.DONT_KILL_APP);
        } catch (RuntimeException e) {
            PortraitExternalStorage.warn("storage", e);
        }
    }

    private void open() {
        if (started) return;
        started = true;
        showOwnFolder(left || !PortraitExternalStorage.inDocuments(this));
        boolean asked = getIntent().getBooleanExtra(LAUNCHER, false);
        String next = PortraitLauncher.wanted(this, asked) ? "PortraitLauncher" : "GameActivity";
        startActivity(new Intent().setClassName(this, "org.love2d.android." + next).putExtra(LAUNCHER, asked));
        finish();
    }
}
