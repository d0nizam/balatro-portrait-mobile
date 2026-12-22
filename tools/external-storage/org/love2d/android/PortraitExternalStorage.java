package org.love2d.android;

import android.content.Context;
import android.os.Build;
import android.os.Environment;
import android.system.Os;
import android.system.OsConstants;
import android.util.Log;

import java.io.File;
import java.io.FileInputStream;
import java.io.FileOutputStream;

/**
 * Moves the game's save folder to shared storage on Android 11+:
 *
 *   /storage/emulated/0/Documents/Balatro/game/save/
 *
 * Mods sit in Mods/ inside that folder. LÖVE keeps using its normal
 * app-private save path (<files>/save/game), which is a symlink to the shared
 * folder. liblove is patched so Lovely reads its mods from <save>/Mods, which
 * goes through the same symlink. Nothing in the game's Lua has to know where
 * the real files are.
 *
 * On Android 10 and older the save folder stays private, but mods still move
 * from the old ASET/Mods folder to <save>/Mods so Lovely finds them there.
 *
 * This file is compiled to smali (see tools/external-storage/README.md) and the
 * generated smali is what build.py injects into the APK.
 */
public final class PortraitExternalStorage {
    private static final String TAG = "BalatroPortrait";
    public static final String MARKER = ".portrait_mod_dir";
    private static final String BACKUP_SUFFIX = ".pre-external-";

    private PortraitExternalStorage() {}

    public static boolean isSupported() {
        return Build.VERSION.SDK_INT >= 30;
    }

    public static boolean hasPermission() {
        if (Build.VERSION.SDK_INT < 30) return false;
        try {
            return Environment.isExternalStorageManager();
        } catch (Throwable t) {
            return false;
        }
    }

    public static File externalRoot() {
        return new File(Environment.getExternalStorageDirectory(), "Documents/Balatro/game/save");
    }

    private static File saveDirectory(Context context) {
        return new File(context.getApplicationContext().getFilesDir(), "save");
    }

    /**
     * True when there is nothing left for the launcher gate to do. Used to
     * skip the permission/setup screen on normal starts.
     */
    public static boolean isReady(Context context) {
        try {
            File saveDir = saveDirectory(context);
            File saveLink = new File(saveDir, "game");
            if (!isSupported()) {
                // On Android 10 and older the only one-time job is moving
                // mods out of the old ASET/Mods folder.
                return !new File(new File(saveDir, "ASET"), "Mods").isDirectory();
            }
            if (!hasPermission()) return false;
            File extRoot = externalRoot();
            return new File(extRoot, MARKER).isFile() && samePath(saveLink, extRoot);
        } catch (Throwable t) {
            return false;
        }
    }

    /**
     * Idempotent setup. Called before LÖVE starts: on first run it copies old
     * internal saves/mods into Documents and replaces the old save folder with
     * a symlink; on later runs it just checks them. Without all-files access it
     * removes any symlink and puts the old internal folder back so the game can
     * still run in app-private storage.
     */
    public static void ensure(Context context) {
        try {
            Context app = context.getApplicationContext();
            File saveDir = new File(app.getFilesDir(), "save");
            File saveLink = new File(saveDir, "game");
            File legacyMods = new File(new File(saveDir, "ASET"), "Mods");

            if (!isSupported()) {
                prepareInternal(saveLink, legacyMods);
                return;
            }
            if (!hasPermission()) {
                restoreInternal(saveLink);
                prepareInternal(saveLink, legacyMods);
                return;
            }

            File extRoot = externalRoot();
            if (!ensureDir(extRoot)) {
                prepareInternal(saveLink, legacyMods);
                return;
            }
            if (!ensureSaveLink(saveLink, extRoot)) {
                prepareInternal(saveLink, legacyMods);
                return;
            }
            migrateLegacyMods(legacyMods, saveLink);
            createMarker(saveLink);
        } catch (Throwable t) {
            Log.w(TAG, "external storage setup failed", t);
        }
    }

    private static void prepareInternal(File saveLink, File legacyMods) {
        if (isSymlink(saveLink)) {
            // A link left by a failed setup: put the old folder back.
            restoreInternal(saveLink);
        }
        if (!ensureDir(saveLink)) return;
        migrateLegacyMods(legacyMods, saveLink);
        createMarker(saveLink);
    }

    private static void createMarker(File saveLink) {
        try {
            File marker = new File(saveLink, MARKER);
            if (!marker.isFile()) marker.createNewFile();
        } catch (Throwable ignored) {}
    }

    private static void migrateLegacyMods(File legacyMods, File saveLink) {
        try {
            if (!legacyMods.isDirectory()) return;
            if (isSymlink(legacyMods)) return;
            File mods = new File(saveLink, "Mods");
            if (samePath(legacyMods, mods)) return;
            if (!ensureDir(mods)) return;
            if (!copyDir(legacyMods, mods)) return;
            File backup = new File(legacyMods.getParentFile(),
                    legacyMods.getName() + BACKUP_SUFFIX + System.currentTimeMillis());
            if (!legacyMods.renameTo(backup)) {
                Log.w(TAG, "could not move old mods folder " + legacyMods);
            }
        } catch (Throwable t) {
            Log.w(TAG, "legacy mod migration failed", t);
        }
    }

    private static boolean ensureSaveLink(File saveLink, File extRoot) {
        try {
            if (samePath(saveLink, extRoot)) return true;
            if (isSymlink(saveLink)) {
                if (!saveLink.delete()) return false;
            } else if (saveLink.exists()) {
                if (!saveLink.isDirectory()) return false;
                if (!copyDir(saveLink, extRoot)) return false;
                File backup = new File(saveLink.getParentFile(),
                        saveLink.getName() + BACKUP_SUFFIX + System.currentTimeMillis());
                if (!saveLink.renameTo(backup)) return false;
                if (!createSymlink(saveLink, extRoot)) {
                    backup.renameTo(saveLink);
                    return false;
                }
                return true;
            }
            return createSymlink(saveLink, extRoot);
        } catch (Throwable t) {
            Log.w(TAG, "could not link save folder", t);
            return false;
        }
    }

    private static boolean createSymlink(File link, File target) {
        try {
            File parent = link.getParentFile();
            if (parent != null && !ensureDir(parent)) return false;
            if (!ensureDir(target)) return false;
            if (isSymlink(link)) link.delete();
            Os.symlink(target.getAbsolutePath(), link.getAbsolutePath());
            return true;
        } catch (Throwable t) {
            Log.w(TAG, "could not create symlink " + link, t);
            return false;
        }
    }

    private static void restoreInternal(File link) {
        try {
            if (!isSymlink(link)) return;
            if (!link.delete()) return;
            File parent = link.getParentFile();
            if (parent == null) return;
            File[] kids = parent.listFiles();
            if (kids == null) return;
            File newest = null;
            for (File kid : kids) {
                if (kid.getName().startsWith(link.getName() + BACKUP_SUFFIX)) {
                    if (newest == null || kid.lastModified() > newest.lastModified()) {
                        newest = kid;
                    }
                }
            }
            if (newest != null) newest.renameTo(link);
        } catch (Throwable t) {
            Log.w(TAG, "could not restore internal folder " + link, t);
        }
    }

    private static boolean ensureDir(File dir) {
        return dir.isDirectory() || dir.mkdirs() || dir.isDirectory();
    }

    private static boolean samePath(File link, File target) {
        try {
            return link.exists() && link.getCanonicalPath().equals(target.getCanonicalPath());
        } catch (Throwable t) {
            return false;
        }
    }

    private static boolean isSymlink(File file) {
        try {
            return OsConstants.S_ISLNK(Os.lstat(file.getAbsolutePath()).st_mode);
        } catch (Throwable t) {
            return false;
        }
    }

    private static boolean copyDir(File src, File dst) {
        if (!ensureDir(dst)) return false;
        File[] kids = src.listFiles();
        if (kids == null) return true;
        for (File kid : kids) {
            if (isSymlink(kid)) continue;
            File out = new File(dst, kid.getName());
            if (kid.isDirectory()) {
                if (!copyDir(kid, out)) return false;
            } else if (kid.isFile()) {
                if (!copyFile(kid, out)) return false;
            }
        }
        return true;
    }

    private static boolean copyFile(File src, File dst) {
        try {
            if (dst.exists()) {
                if (dst.isDirectory()) return false;
                // The newer copy wins when the same file exists on both sides.
                if (src.lastModified() <= dst.lastModified()) return true;
            }
            File parent = dst.getParentFile();
            if (parent != null && !ensureDir(parent)) return false;
            File tmp = new File(parent, dst.getName() + ".portrait_tmp");
            if (tmp.exists()) tmp.delete();
            FileInputStream in = null;
            FileOutputStream out = null;
            boolean ok = false;
            try {
                in = new FileInputStream(src);
                out = new FileOutputStream(tmp);
                byte[] buffer = new byte[16384];
                int count;
                while ((count = in.read(buffer)) > 0) out.write(buffer, 0, count);
                out.flush();
                ok = true;
            } finally {
                try { if (in != null) in.close(); } catch (Throwable ignored) {}
                try { if (out != null) out.close(); } catch (Throwable ignored) {}
            }
            if (!ok) {
                tmp.delete();
                return false;
            }
            if (!tmp.renameTo(dst)) {
                if (dst.exists()) dst.delete();
                if (!tmp.renameTo(dst)) {
                    tmp.delete();
                    return false;
                }
            }
            return true;
        } catch (Throwable t) {
            Log.w(TAG, "could not copy " + src, t);
            return false;
        }
    }
}
