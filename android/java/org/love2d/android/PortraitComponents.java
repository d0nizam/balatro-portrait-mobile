package org.love2d.android;

import android.app.AppComponentFactory;
import android.content.pm.ApplicationInfo;

import dalvik.system.PathClassLoader;

import java.io.File;

/**
 * Android 10 and newer ask this, before anything of the app runs, where its classes come from.
 * With a Discord pack installed they come from the APK and the pack together, so its classes
 * and libraries are found the way they would be in the APK. Without one nothing changes.
 */
public final class PortraitComponents extends AppComponentFactory {
    @Override
    public ClassLoader instantiateClassLoader(ClassLoader own, ApplicationInfo app) {
        File files = new File(app.dataDir, "files");
        if (!PortraitDiscord.isInstalled(files)) return own;
        return new PathClassLoader(app.sourceDir + File.pathSeparator + PortraitDiscord.classes(files),
                app.nativeLibraryDir + File.pathSeparator + PortraitDiscord.folder(files), own.getParent());
    }
}
