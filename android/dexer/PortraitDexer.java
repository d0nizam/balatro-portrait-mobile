package org.love2d.android;

import com.android.tools.r8.CompilationMode;
import com.android.tools.r8.D8;
import com.android.tools.r8.D8Command;
import com.android.tools.r8.OutputMode;

import java.io.File;
import java.util.Collection;
import java.util.function.IntFunction;

/**
 * Turns the Java classes of Discord's SDK into Android's own format, on the phone: D8, the
 * tool every Android app is built with, cut down to this one call. compile.py makes
 * dexer.jar of it, which is data in the launcher's APK until a player adds Discord.
 */
public final class PortraitDexer {
    private PortraitDexer() {}

    public static void run(File[] jars, File out, int android) throws Exception {
        D8Command.Builder command = D8Command.builder().setMode(CompilationMode.RELEASE).setMinApiLevel(android)
                .setOutput(out.toPath(), OutputMode.DexIndexed);
        for (File jar : jars) command.addProgramFiles(jar.toPath());
        D8.run(command.build());
    }

    /** Collection.toArray(IntFunction), for D8 on Android 10 to 12. */
    public static Object[] toArray(Collection<?> all, IntFunction<Object[]> make) { return all.toArray(make.apply(0)); }
}
