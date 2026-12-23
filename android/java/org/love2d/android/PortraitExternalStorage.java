package org.love2d.android;

import android.app.Activity;
import android.content.Context;
import android.content.Intent;
import android.os.Build;
import android.os.Environment;
import android.system.Os;
import android.system.OsConstants;
import android.util.Log;

import java.io.File;
import java.io.IOException;
import java.text.SimpleDateFormat;
import java.util.Date;
import java.util.Locale;

/**
 * Saves and mods in shared storage on Android 11 and newer:
 *
 *   Documents/Balatro/game/save/    saves
 *   Documents/Balatro/ASET/Mods/    mods
 *   Documents/Balatro/backups/      a save that was replaced
 *
 * LÖVE and Lovely keep their own paths, files/save/game and files/save/ASET, which become
 * symlinks. Documents/Balatro has the layout Balatro Mod Manager looks for, a folder with
 * ASET/Mods in it.
 *
 * All-files access is offered, not required: without it both folders stay private to the app.
 * On Android 10 and older they always do.
 */
public final class PortraitExternalStorage {
    static final String TAG = "BalatroPortrait";

    /** Nothing to do, start the game. */
    public static final int READY = 0;
    /** No access and never asked. */
    public static final int ASK = 1;
    /** The saves are in Documents, and the access to them was taken away. */
    public static final int LOST = 2;
    /** Access, and folders still to be moved. */
    public static final int MOVE = 3;
    /** The same, with a save in both places. */
    public static final int TWO_SAVES = 4;

    private static final String DECLINED = "storage_private";

    private PortraitExternalStorage() {}

    public static File saveRoot(Context context) {
        return new File(context.getFilesDir(), "save");
    }

    private static File saves(Context context) { return new File(saveRoot(context), "game"); }

    private static File mods(Context context) { return new File(saveRoot(context), "ASET"); }

    /** Where mods go right now, through the link when there is one. */
    public static File modsFolder(Context context) { return new File(mods(context), "Mods"); }

    public static File savesFolder(Context context) { return saves(context); }

    /** The launcher's own files. Outside files/save, which the phone's file manager shows. */
    static File launcher(Context context) { return new File(context.getFilesDir(), "portrait_launcher"); }

    /** The app's saves as they were when Documents took over, for a player who takes the access back. */
    private static File kept(Context context) { return new File(context.getFilesDir(), "game.before-documents"); }

    public static File sharedRoot() {
        return new File(Environment.getExternalStorageDirectory(), "Documents/Balatro");
    }

    private static File sharedSaves() { return new File(sharedRoot(), "game/save"); }

    private static File sharedMods() { return new File(sharedRoot(), "ASET"); }

    private static File backups(Context context) { return new File(saveRoot(context), "backups"); }

    private static File sharedBackups() { return new File(sharedRoot(), "backups"); }

    public static boolean isSupported() { return Build.VERSION.SDK_INT >= 30; }

    public static boolean hasAccess() {
        return isSupported() && Environment.isExternalStorageManager();
    }

    public static int state(Context context) {
        if (!isSupported()) return READY;
        boolean linked = isLink(saves(context)) || isLink(mods(context));
        if (!hasAccess()) {
            if (linked) return LOST;
            return new File(context.getFilesDir(), DECLINED).exists() ? READY : ASK;
        }
        if (leadsTo(saves(context), sharedSaves()) && leadsTo(mods(context), sharedMods())) return READY;
        boolean own = !isLink(saves(context)) && lastPlayed(saves(context)) > 0;
        return own && lastPlayed(sharedSaves()) > 0 ? TWO_SAVES : MOVE;
    }

    /** Everything of the player's is in Documents, and files/save has only the links to it. */
    static boolean inDocuments(Context context) { return hasAccess() && state(context) == READY; }

    /** When a profile in this folder was last written, 0 without one. */
    private static long lastPlayed(File folder) {
        long last = 0;
        for (int slot = 1; slot <= 3; slot++) {
            last = Math.max(last, new File(folder, slot + "/profile.jkr").lastModified());
        }
        return last;
    }

    public static long lastPlayedHere(Context context) { return lastPlayed(saves(context)); }

    public static long lastPlayedInDocuments() { return lastPlayed(sharedSaves()); }

    /**
     * Puts right what the first launchers did. LÖVE called the save folder app_process64 there,
     * after the program that runs every Android app, so the game played beside its own folder and
     * Documents stayed empty. Two saves are never mixed: with one in Documents too, state() has
     * the player choose; otherwise the one played last stays and the other goes to backups.
     */
    public static void adopt(Context context) throws IOException {
        File old = new File(saveRoot(context), "portrait_launcher");
        if (old.isDirectory()) rename(old, launcher(context));
        File own = saves(context);
        for (String name : new String[] {"app_process64", "app_process32"}) {
            File stray = new File(saveRoot(context), name);
            if (!stray.isDirectory()) continue;
            if (isLink(own)) {
                if (!own.delete()) throw new IOException("cannot remove " + own);
            } else if (own.isDirectory()) {
                File loser = lastPlayed(own) > lastPlayed(stray) ? stray : own;
                if (lastPlayed(loser) > 0) copyTree(loser, freshBackup(context), false);
                deleteTree(loser);
            }
            if (stray.isDirectory()) rename(stray, own);
        }
    }

    private static void rename(File from, File to) throws IOException {
        if (!from.renameTo(to)) throw new IOException("cannot move " + from);
    }

    /** The player said no: keep to the app's own folders and do not ask again. */
    public static void stayPrivate(Context context) throws IOException {
        unlink(saves(context));
        restore(context);
        unlink(mods(context));
        mkdirs(modsFolder(context));
        new File(context.getFilesDir(), DECLINED).createNewFile();
    }

    private static void unlink(File folder) throws IOException {
        if (!isLink(folder)) return;
        if (!folder.delete()) throw new IOException("cannot remove " + folder);
    }

    private static void restore(Context context) throws IOException {
        if (kept(context).isDirectory() && !saves(context).exists()) rename(kept(context), saves(context));
    }

    /**
     * Moves the app's saves and mods to Documents and links them. With a save in both places
     * `useOwn` says which one stays; the other goes to backups whole, the two are never mixed.
     * A step that fails leaves its folder as it was.
     */
    public static void move(Context context, boolean useOwn) throws IOException {
        File own = saves(context);
        File shared = sharedSaves();
        if (!leadsTo(own, shared)) {
            if (!isLink(own) && own.isDirectory()) {
                if (lastPlayed(own) > 0 && lastPlayed(shared) > 0) {
                    File loser = useOwn ? shared : own;
                    copyTree(loser, freshBackup(context), false);
                    if (useOwn) deleteTree(shared);
                    if (useOwn) copyTree(own, shared, false);
                } else {
                    copyTree(own, shared, false);
                }
                deleteTree(kept(context));
                rename(own, kept(context));
            }
            try {
                link(own, shared);
            } catch (IOException e) {
                // The app's own copy goes back rather than start with an empty folder.
                restore(context);
                throw e;
            }
        }

        File ownMods = mods(context);
        if (!leadsTo(ownMods, sharedMods())) {
            if (!isLink(ownMods) && ownMods.isDirectory()) {
                // A mod already in Documents is the one the player sees and edits.
                copyTree(ownMods, sharedMods(), true);
                deleteTree(ownMods);
            }
            link(ownMods, sharedMods());
        }
        mkdirs(modsFolder(context));

        File ownBackups = backups(context);
        if (ownBackups.isDirectory()) {
            copyTree(ownBackups, sharedBackups(), true);
            deleteTree(ownBackups);
        }
        new File(context.getFilesDir(), DECLINED).delete();
    }

    /** A new folder for a save about to be replaced. */
    static File freshBackup(Context context) {
        File backups = hasAccess() ? sharedBackups() : backups(context);
        String day = new SimpleDateFormat("yyyy-MM-dd_HH-mm-ss", Locale.US).format(new Date());
        File folder = new File(backups, day);
        for (int n = 2; folder.exists(); n++) folder = new File(backups, day + "_" + n);
        return folder;
    }

    /**
     * Called from GameActivity.onCreate. The recents screen can bring the game back without
     * the gate; if the access was taken away in between, its save folder is a dead link and
     * nothing would be saved, so the gate gets its say first.
     */
    public static void guard(Activity game) {
        if (state(game) != LOST) return;
        game.startActivity(new Intent().setClassName(game, "org.love2d.android.PortraitStorageGate")
                .addFlags(Intent.FLAG_ACTIVITY_NEW_TASK | Intent.FLAG_ACTIVITY_CLEAR_TASK));
        android.os.Process.killProcess(android.os.Process.myPid());
    }

    // ── files ──

    private static void link(File from, File to) throws IOException {
        mkdirs(to);
        mkdirs(from.getParentFile());
        if (isLink(from) && !from.delete()) throw new IOException("cannot replace " + from);
        try {
            Os.symlink(to.getPath(), from.getPath());
        } catch (Exception e) {
            throw new IOException("cannot link " + from + ": " + e.getMessage());
        }
    }

    private static boolean isLink(File file) {
        try {
            return OsConstants.S_ISLNK(Os.lstat(file.getPath()).st_mode);
        } catch (Exception e) {
            return false;
        }
    }

    private static boolean leadsTo(File link, File target) {
        try {
            return isLink(link) && target.isDirectory()
                    && link.getCanonicalPath().equals(target.getCanonicalPath());
        } catch (IOException e) {
            return false;
        }
    }

    static void mkdirs(File folder) throws IOException {
        if (!folder.isDirectory() && !folder.mkdirs() && !folder.isDirectory()) {
            throw new IOException("cannot make " + folder);
        }
    }

    /** With `keepExisting` a file or folder already at the target stays as it is. */
    static void copyTree(File from, File to, boolean keepExisting) throws IOException {
        mkdirs(to);
        File[] items = from.listFiles();
        if (items == null) throw new IOException("cannot read " + from);
        for (File item : items) {
            File target = new File(to, item.getName());
            if (item.isDirectory()) {
                // Two levels down (ASET/Mods/<mod>) a whole mod is one thing.
                boolean mod = keepExisting && from.getName().equals("Mods");
                if (!(mod && target.exists())) copyTree(item, target, keepExisting);
            } else if (!(keepExisting && target.exists())) {
                PortraitFiles.copy(item, target);
            }
        }
    }

    static void deleteTree(File file) throws IOException {
        if (isLink(file)) {
            if (!file.delete()) throw new IOException("cannot delete " + file);
            return;
        }
        File[] items = file.listFiles();
        if (items != null) for (File item : items) deleteTree(item);
        if (file.exists() && !file.delete()) throw new IOException("cannot delete " + file);
    }

    static void warn(String what, Throwable error) {
        Log.w(TAG, what, error);
    }
}
