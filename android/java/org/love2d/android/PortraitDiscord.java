package org.love2d.android;

import android.app.Activity;
import android.system.Os;

import java.io.File;
import java.io.IOException;
import java.net.HttpURLConnection;
import java.net.URL;
import java.util.Enumeration;
import java.util.HashMap;
import java.util.Locale;
import java.util.Map;
import java.util.regex.Matcher;
import java.util.regex.Pattern;
import java.util.zip.ZipEntry;
import java.util.zip.ZipException;
import java.util.zip.ZipFile;

/**
 * Discord in the launcher's game. The SDK is Discord's own and never in this APK: the player
 * brings a pack made from it by discord-rpc/tools/make_pack.py, as a file or through the
 * discord-sdk.env of the private repository it was put in. PortraitComponents then makes the
 * pack a part of the app, and the game finds Discord as in an APK built with it.
 */
public final class PortraitDiscord {
    static final String PACK = "balatro-discord-pack.zip";
    /** make_pack.py's FORMAT. A pack of another one is not looked at, and has to be made again. */
    private static final int FORMAT = 1;
    private static final String CLASSES = "discord.jar";
    private static final String BRIDGE = "libbalatro_discord_rpc.so";

    private static final Pattern PART = Pattern.compile("discord\\.jar|lib[\\w+.-]+\\.so");
    private static final Pattern REPOSITORY = Pattern.compile(
            "https://(?:api\\.github\\.com/repos|github\\.com|raw\\.githubusercontent\\.com)/([\\w.-]+/[\\w.-]+).*");
    /** The key goes only to an address of this form. */
    private static final Pattern ASSET = Pattern.compile("\"url\"\\s*:\\s*\"(https://api\\.github\\.com/repos/[^\"]+)\"[^{}]*"
            + "\"name\"\\s*:\\s*\"" + Pattern.quote(PACK) + "\"");

    /** Something the player can put right; the message says what. */
    static final class Refused extends IOException {
        Refused(PortraitText text, Object... values) { super(text.get(values)); }
    }

    private PortraitDiscord() {}

    static File folder(File files) { return new File(files, "save/portrait_launcher/discord-" + FORMAT); }

    static File classes(File files) { return new File(folder(files), CLASSES); }

    static boolean isInstalled(File files) { return classes(files).isFile(); }

    static void remove(File files) throws IOException { PortraitExternalStorage.deleteTree(folder(files)); }

    /** Takes the pack, or the discord-sdk.env that says where it is. The env file's key is used here and not kept. */
    static void install(File chosen, File files, PortraitInstaller.Progress progress) throws IOException {
        byte[] start = PortraitFiles.start(chosen, 4);
        if (start.length == 4 && start[0] == 'P' && start[1] == 'K') {
            unpack(chosen, null, files);
            return;
        }
        Map<String, String> env = chosen.length() > 65536 ? new HashMap<String, String>()
                : env(new String(PortraitFiles.read(chosen), "UTF-8"));
        String url = env.get("BALATRO_DISCORD_SDK_URL");
        if (url == null) throw new Refused(PortraitText.DISCORD_NOT_IT);
        Matcher repository = REPOSITORY.matcher(url);
        if (!repository.matches()) throw new Refused(PortraitText.DISCORD_NOT_GITHUB);
        String name = repository.group(1);
        String key = env.get("BALATRO_DISCORD_SDK_TOKEN");
        String releases = new String(PortraitFiles.read(get("https://api.github.com/repos/" + name + "/releases?per_page=100",
                key, "application/vnd.github+json").getInputStream()), "UTF-8");
        Matcher asset = ASSET.matcher(releases);
        if (!asset.find()) throw new Refused(PortraitText.DISCORD_NO_PACK, name);
        File pack = new File(folder(files).getPath() + ".zip");
        try {
            HttpURLConnection http = get(asset.group(1), key, "application/octet-stream");
            PortraitFiles.write(new PortraitFiles.Counted(http.getInputStream(), http.getContentLength(), progress), pack);
            unpack(pack, env.get("BALATRO_DISCORD_SDK_SHA256"), files);
        } finally {
            pack.delete();
        }
    }

    /** KEY=value lines as auto_setup.py reads them: with or without export and quotes. */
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
            String name = line.substring(0, equals).trim();
            if (!value.isEmpty() && !found.containsKey(name)) found.put(name, value);
        }
        return found;
    }

    private static HttpURLConnection get(String url, String key, String accept) throws IOException {
        String host = new URL(url).getHost();
        for (int hop = 0; hop < 5; hop++) {
            HttpURLConnection http = (HttpURLConnection) new URL(url).openConnection();
            http.setInstanceFollowRedirects(false);
            http.setConnectTimeout(20000);
            http.setReadTimeout(60000);
            http.setRequestProperty("Accept", accept);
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

    /** All of it or nothing: the one installed before stays until the new one is whole. */
    private static void unpack(File pack, String sdk, File files) throws IOException {
        File folder = folder(files);
        File fresh = new File(folder.getPath() + ".new");
        PortraitExternalStorage.deleteTree(fresh);
        try {
            ZipFile zip = new ZipFile(pack);
            try {
                ZipEntry json = zip.getEntry("pack.json");
                String about = json == null ? "" : new String(PortraitFiles.read(zip.getInputStream(json)), "UTF-8");
                if (!Pattern.compile("\"format\"\\s*:\\s*" + FORMAT + "\\b").matcher(about).find()) throw new Refused(PortraitText.DISCORD_NOT_IT);
                if (sdk != null && !about.contains("\"" + sdk.toLowerCase(Locale.ROOT) + "\"")) throw new Refused(PortraitText.DISCORD_OTHER_SDK);
                for (Enumeration<? extends ZipEntry> all = zip.entries(); all.hasMoreElements();) {
                    ZipEntry entry = all.nextElement();
                    if (!PART.matcher(entry.getName()).matches()) continue;
                    File part = new File(fresh, entry.getName());
                    PortraitFiles.write(zip.getInputStream(entry), part);
                    // Android 14 loads no code from a file that can be written to.
                    if (!part.setReadOnly()) throw new IOException("cannot protect " + part);
                }
            } finally {
                zip.close();
            }
            if (!new File(fresh, CLASSES).isFile() || !new File(fresh, BRIDGE).isFile()) throw new Refused(PortraitText.DISCORD_NOT_IT);
            PortraitExternalStorage.deleteTree(folder);
            if (!fresh.renameTo(folder)) throw new IOException("cannot write " + folder);
        } catch (ZipException e) {
            throw new Refused(PortraitText.DISCORD_NOT_IT);
        } finally {
            PortraitExternalStorage.deleteTree(fresh);
        }
    }

    /** Called from GameActivity.onCreate, where Discord's SDK asks for the activity. It must never stop the game. */
    public static void attach(Activity game) {
        if (!isInstalled(game.getFilesDir())) return;
        try {
            Class.forName("com.balatro.discordrpc.DiscordRpcBootstrap", true, game.getClassLoader())
                    .getMethod("onGameActivityCreate", Activity.class).invoke(null, game);
        } catch (Throwable e) {
            PortraitExternalStorage.warn("discord", e);
            try {
                // For Options > Diagnostics (src/portrait_discord.lua).
                Os.setenv("BALATRO_DISCORD_ERROR", String.valueOf(e), true);
            } catch (Exception none) {
                PortraitExternalStorage.warn("discord", none);
            }
        }
    }
}
