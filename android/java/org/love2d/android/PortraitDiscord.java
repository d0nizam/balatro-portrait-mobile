package org.love2d.android;

import android.app.Activity;
import android.system.Os;

import java.io.File;
import java.io.FileInputStream;
import java.io.IOException;
import java.io.InputStream;
import java.net.HttpURLConnection;
import java.net.URL;
import java.security.MessageDigest;
import java.util.ArrayList;
import java.util.Arrays;
import java.util.Collections;
import java.util.HashMap;
import java.util.List;
import java.util.Map;
import java.util.regex.Pattern;
import java.util.zip.ZipEntry;
import java.util.zip.ZipException;
import java.util.zip.ZipFile;

/**
 * Discord in the launcher's game. The SDK is Discord's to hand out and never in this APK: the
 * player downloads it from Discord, and this takes the Android part of it, discord_partner_sdk.aar.
 * Its Java classes are turned into Android's format here (PortraitDexer), and PortraitComponents
 * makes the result a part of the app, so the game finds it as in an APK built with it.
 */
public final class PortraitDiscord {
    /** Where an app gets the SDK. */
    static final String PORTAL = "https://discord.com/developers/applications";

    /** Raise it when what is in the folder changes: an older one is then not looked at. */
    private static final int FORMAT = 2;
    private static final String AAR = "discord_partner_sdk.aar";
    private static final String CLASSES = "discord.jar";
    private static final String LIBRARY = "libdiscord_partner_sdk.so";
    private static final String ENTRY = "com.discord.socialsdk.DiscordSocialSdkInit";
    /** The names Discord gives its downloads, with what a browser adds to a second copy. */
    private static final Pattern DOWNLOAD = Pattern.compile(
            "(?i)(?:DiscordSocialSdk.*\\.(?:zip|aar)|discord_social_sdk.*\\.zip|discord_partner_sdk.*\\.aar)");

    /** Something the player can put right; the message says what. */
    static final class Refused extends IOException {
        Refused(PortraitText text, Object... values) { super(text.get(values)); }
    }

    /** PortraitDexer.run, which is loaded only when it is needed. */
    interface Dexer {
        void run(File[] jars, File out) throws Exception;
    }

    private PortraitDiscord() {}

    static File folder(File files) { return new File(files, "save/portrait_launcher/discord-" + FORMAT); }

    static File classes(File files) { return new File(folder(files), CLASSES); }

    static boolean isInstalled(File files) { return classes(files).isFile(); }

    /** Whether the SDK is in the APK itself: build.py --discord-rpc. */
    static boolean isInside(ClassLoader app, File files) {
        try {
            Class.forName(ENTRY, false, app);
            return !isInstalled(files);
        } catch (ClassNotFoundException e) {
            return false;
        }
    }

    static void remove(File files) throws IOException { PortraitExternalStorage.deleteTree(folder(files)); }

    /** The newest SDK in a folder, or else a discord-sdk.env that says where one is. Null without either. */
    static File find(File downloads) {
        File[] files = downloads.listFiles();
        File newest = null;
        File env = null;
        for (File file : files == null ? new File[0] : files) {
            if (DOWNLOAD.matcher(file.getName()).matches()) {
                if (newest == null || file.lastModified() > newest.lastModified()) newest = file;
            } else if (file.getName().equals("discord-sdk.env") || file.getName().equals(".discord-sdk-env")) {
                env = file;
            }
        }
        return newest != null ? newest : env;
    }

    /**
     * Takes Discord's zip, the .aar out of it, or a discord-sdk.env: the address of a private
     * copy and its key, as tools/discord_sdk.py reads it. The key is used here and not kept. All of
     * it goes in or nothing: what was installed before stays until the new one is whole.
     */
    static void install(File chosen, File files, String abi, Dexer dexer, PortraitInstaller.Progress progress) throws Exception {
        File folder = folder(files);
        File work = new File(folder.getPath() + ".new");
        PortraitExternalStorage.deleteTree(work);
        PortraitExternalStorage.mkdirs(work);
        try {
            File sdk = chosen;
            String sum = null;
            if (!isZip(chosen)) {
                Map<String, String> env = chosen.length() > 65536 ? Collections.<String, String>emptyMap()
                        : env(new String(PortraitFiles.read(chosen), "UTF-8"));
                String url = env.get("BALATRO_DISCORD_SDK_URL");
                if (url == null || !url.startsWith("https://")) throw new Refused(PortraitText.DISCORD_NOT_IT);
                sdk = new File(work, "download");
                sum = env.get("BALATRO_DISCORD_SDK_SHA256");
                HttpURLConnection http = get(url, env.get("BALATRO_DISCORD_SDK_TOKEN"));
                PortraitFiles.write(new PortraitFiles.Counted(http.getInputStream(), http.getContentLength(), progress), sdk);
            }
            File aar = aar(sdk, new File(work, AAR), progress);
            if (sum != null && !sum.equalsIgnoreCase(sha256(aar))) throw new Refused(PortraitText.DISCORD_OTHER_SDK);
            File ready = new File(work, "ready");
            List<File> jars = unpack(aar, work, ready, abi);
            dexer.run(jars.toArray(new File[0]), new File(ready, CLASSES));
            // Android 14 loads no code from a file that can be written to.
            for (File part : ready.listFiles()) if (!part.setReadOnly()) throw new IOException("cannot protect " + part);
            if (!new File(ready, CLASSES).isFile()) throw new IOException("no classes came out");
            PortraitExternalStorage.deleteTree(folder);
            if (!ready.renameTo(folder)) throw new IOException("cannot write " + folder);
        } catch (ZipException e) {
            throw new Refused(PortraitText.DISCORD_NOT_IT);
        } finally {
            PortraitExternalStorage.deleteTree(work);
        }
    }

    private static boolean isZip(File file) throws IOException {
        byte[] start = PortraitFiles.start(file, 2);
        return start.length == 2 && start[0] == 'P' && start[1] == 'K';
    }

    /** The .aar itself, or the one inside Discord's zip, written to `out`. */
    private static File aar(File sdk, File out, PortraitInstaller.Progress progress) throws IOException {
        ZipFile zip = new ZipFile(sdk);
        try {
            if (zip.getEntry("AndroidManifest.xml") != null) return sdk;
            ZipEntry inside = null;
            for (ZipEntry entry : Collections.list(zip.entries())) {
                if (!entry.getName().endsWith("/" + AAR) && !entry.getName().equals(AAR)) continue;
                if (inside == null || entry.getName().contains("/release/")) inside = entry;
            }
            if (inside == null) throw new Refused(PortraitText.DISCORD_NOT_IT);
            PortraitFiles.write(new PortraitFiles.Counted(zip.getInputStream(inside), inside.getSize(), progress), out);
            return out;
        } finally {
            zip.close();
        }
    }

    /** The libraries for this phone go to `ready`; the Java classes come back, still to be turned into Android's. */
    private static List<File> unpack(File aar, File work, File ready, String abi) throws IOException {
        List<File> jars = new ArrayList<File>();
        ZipFile zip = new ZipFile(aar);
        try {
            for (ZipEntry entry : Collections.list(zip.entries())) {
                List<String> path = Arrays.asList(entry.getName().split("/"));
                String name = path.get(path.size() - 1);
                if (name.equals("classes.jar") || (path.get(0).equals("libs") && name.endsWith(".jar"))) {
                    File jar = new File(work, jars.size() + ".jar");
                    PortraitFiles.write(zip.getInputStream(entry), jar);
                    jars.add(jar);
                } else if (name.endsWith(".so") && !name.equals("libc++_shared.so") && (path.contains(abi) || path.contains("android." + abi))) {
                    // The app has its own C++ library, and all in one process must share it.
                    PortraitFiles.write(zip.getInputStream(entry), new File(ready, name));
                }
            }
        } finally {
            zip.close();
        }
        if (jars.isEmpty() || !new File(ready, LIBRARY).isFile()) throw new Refused(PortraitText.DISCORD_NOT_IT);
        return jars;
    }

    private static String sha256(File file) throws Exception {
        MessageDigest digest = MessageDigest.getInstance("SHA-256");
        InputStream in = new FileInputStream(file);
        try {
            byte[] buffer = new byte[65536];
            for (int count; (count = in.read(buffer)) > 0;) digest.update(buffer, 0, count);
        } finally {
            in.close();
        }
        StringBuilder text = new StringBuilder();
        for (byte b : digest.digest()) text.append(String.format("%02x", b));
        return text.toString();
    }

    /** KEY=value lines, with or without export and quotes. */
    static Map<String, String> env(String text) {
        Map<String, String> found = new HashMap<String, String>();
        for (String raw : text.split("\n")) {
            String line = raw.trim();
            if (line.startsWith("export ")) line = line.substring(7).trim();
            int equals = line.indexOf('=');
            if (line.startsWith("#") || equals < 0) continue;
            String value = line.substring(equals + 1).trim();
            if (value.length() >= 2 && (value.charAt(0) == '"' || value.charAt(0) == '\'') && value.charAt(0) == value.charAt(value.length() - 1)) {
                value = value.substring(1, value.length() - 1);
            }
            if (!value.isEmpty()) found.put(line.substring(0, equals).trim(), value);
        }
        return found;
    }

    private static HttpURLConnection get(String url, String key) throws IOException {
        String host = new URL(url).getHost();
        for (int hop = 0; hop < 5; hop++) {
            HttpURLConnection http = (HttpURLConnection) new URL(url).openConnection();
            http.setInstanceFollowRedirects(false);
            http.setConnectTimeout(20000);
            http.setReadTimeout(60000);
            // GitHub gives the file itself, not a description of it, only for this.
            http.setRequestProperty("Accept", "application/octet-stream");
            http.setRequestProperty("User-Agent", "balatro-portrait-launcher");
            // GitHub passes the file on to another host, which must not see the key.
            if (key != null && http.getURL().getHost().equals(host)) http.setRequestProperty("Authorization", "Bearer " + key);
            int code = http.getResponseCode();
            if (code == 200) return http;
            String next = http.getHeaderField("Location");
            http.disconnect();
            if (code / 100 != 3 || next == null || !next.startsWith("https://")) throw new Refused(PortraitText.DISCORD_NO_ACCESS, code);
            url = next;
        }
        throw new IOException("too many redirects");
    }

    /** Called from GameActivity.onCreate, where Discord's SDK asks for the activity. It must never stop the game. */
    public static void attach(Activity game) {
        if (!isInstalled(game.getFilesDir()) && !isInside(game.getClassLoader(), game.getFilesDir())) return;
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
