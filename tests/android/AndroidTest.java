package org.love2d.android;

import android.app.Activity;
import android.content.Context;
import android.content.pm.ApplicationInfo;
import android.os.Build;
import android.os.Environment;
import android.system.Os;

import dalvik.system.PathClassLoader;

import java.io.ByteArrayInputStream;
import java.io.File;
import java.io.FileInputStream;
import java.io.IOException;
import java.io.InputStream;
import java.net.HttpURLConnection;
import java.net.URL;
import java.net.URLConnection;
import java.net.URLStreamHandler;
import java.nio.file.Files;
import java.nio.file.Path;
import java.util.ArrayList;
import java.util.Arrays;
import java.util.HashMap;
import java.util.HashSet;
import java.util.List;
import java.util.Map;
import java.util.TreeSet;
import java.util.stream.Stream;

/** The launcher's and the storage gate's logic on a PC, over stand-ins for the few Android classes it uses. */
public class AndroidTest {
    private static int failed;

    private static void check(String name, Object got, Object want) {
        boolean ok = want.equals(got);
        System.out.println((ok ? "ok   " : "FAIL ") + name + (ok ? "" : "\n       got  " + got + "\n       want " + want));
        if (!ok) failed++;
    }

    public static void main(final String[] args) throws Exception {
        if (args[0].equals("build")) {
            // build PAYLOAD GAME OUT [option...]
            File out = new File(args[3]);
            PortraitInstaller installer = payload(args[1]);
            PortraitInstaller.Game game = new PortraitInstaller.Game(new File(args[2]), new File(out.getPath() + ".inner"));
            try {
                installer.build(game, new HashSet<String>(Arrays.asList(args).subList(4, args.length)), out, percent -> { });
            } finally {
                game.close();
            }
            System.out.println(game.version + " " + (game.mobile ? "mobile" : "steam"));
            return;
        }
        storage();
        install(args[1], new File(args[2]), new File(args[3]), new File(args[4]));
        discord(new File(args[5]));
        System.out.println(failed == 0 ? "all passed" : failed + " failed");
        System.exit(failed == 0 ? 0 : 1);
    }

    private static PortraitInstaller payload(final String folder) {
        return new PortraitInstaller(new PortraitInstaller.Payload() {
            @Override
            public InputStream open(String name) throws IOException { return new FileInputStream(new File(folder, name)); }
        });
    }

    // ── saves and mods ──

    private static Path base;
    private static Context app;

    private static void fresh() throws IOException {
        base = Files.createTempDirectory("portrait");
        app = new Context();
        app.files = base.resolve("files").toFile();
        app.files.mkdirs();
        Environment.shared = base.resolve("sdcard").toFile();
        Environment.shared.mkdirs();
        Environment.access = true;
        Build.VERSION.SDK_INT = 34;
        Os.refuse = false;
    }

    private static void put(String name, String text, long day) throws IOException {
        Path path = base.resolve(name);
        Files.createDirectories(path.getParent());
        Files.write(path, text.getBytes("UTF-8"));
        path.toFile().setLastModified(1700000000000L + day * 86400000L);
    }

    private static String get(String name) throws IOException {
        Path path = base.resolve(name);
        return Files.isRegularFile(path) ? new String(Files.readAllBytes(path), "UTF-8") : "-";
    }

    /** Every file outside backups, whatever its path goes through. */
    private static String tree(String folder) throws IOException {
        TreeSet<String> names = new TreeSet<String>();
        try (Stream<Path> all = Files.walk(base.resolve(folder))) {
            all.filter(Files::isRegularFile).forEach(p -> names.add(base.relativize(p).toString()));
        }
        return names.toString();
    }

    private static int state() { return PortraitExternalStorage.state(app); }

    private static void storage() throws IOException {
        String save = "sdcard/Documents/Balatro/game/save/";
        String mods = "sdcard/Documents/Balatro/ASET/Mods/";

        fresh();
        Environment.access = false;
        check("first start without access: ask", state(), PortraitExternalStorage.ASK);
        PortraitExternalStorage.stayPrivate(app);
        check("refused: the game starts", state(), PortraitExternalStorage.READY);
        check("refused: the mod folder is there", Files.isDirectory(base.resolve("files/save/ASET/Mods")), true);
        put("files/save/game/1/profile.jkr", "played", 5);
        put("files/save/ASET/Mods/Steamodded/a.lua", "mod", 5);
        Environment.access = true;
        check("access given later: move", state(), PortraitExternalStorage.MOVE);
        PortraitExternalStorage.move(app, true);
        check("moved", state(), PortraitExternalStorage.READY);
        check("the save is in Documents", get(save + "1/profile.jkr"), "played");
        check("and LOVE finds it at its own path", get("files/save/game/1/profile.jkr"), "played");
        check("mods are under Documents/Balatro/ASET/Mods", get(mods + "Steamodded/a.lua"), "mod");
        check("and Lovely finds them at its own path", get("files/save/ASET/Mods/Steamodded/a.lua"), "mod");

        put(save + "1/profile.jkr", "a week later", 12);
        Environment.access = false;
        check("access taken away: say so", state(), PortraitExternalStorage.LOST);
        PortraitExternalStorage.stayPrivate(app);
        check("played on without it: starts", state(), PortraitExternalStorage.READY);
        check("with the older save", get("files/save/game/1/profile.jkr"), "played");
        check("Documents is untouched", get(save + "1/profile.jkr"), "a week later");
        put("files/save/game/1/profile.jkr", "separate", 13);
        Environment.access = true;
        check("access back: two saves", state(), PortraitExternalStorage.TWO_SAVES);
        PortraitExternalStorage.move(app, false);
        check("Documents chosen", get(save + "1/profile.jkr"), "a week later");
        check("the other is in backups", tree("sdcard/Documents/Balatro/backups").contains("1/profile.jkr"), true);
        check("mods survived it all", get("files/save/ASET/Mods/Steamodded/a.lua"), "mod");

        fresh();
        put(save + "1/profile.jkr", "old", 1);
        put(save + "2/profile.jkr", "old second", 1);
        put("files/save/game/1/profile.jkr", "new", 2);
        check("reinstalled over an old save: two saves", state(), PortraitExternalStorage.TWO_SAVES);
        PortraitExternalStorage.move(app, true);
        check("the app's chosen", get(save + "1/profile.jkr"), "new");
        check("never mixed with the other", get(save + "2/profile.jkr"), "-");
        check("the other is whole in backups", tree("sdcard/Documents/Balatro/backups").contains("2/profile.jkr"), true);

        fresh();
        put(save + "1/profile.jkr", "kept", 1);
        check("reinstalled, nothing in the app: move", state(), PortraitExternalStorage.MOVE);
        PortraitExternalStorage.move(app, true);
        check("the old save is back", get("files/save/game/1/profile.jkr"), "kept");

        fresh();
        put(mods + "Talisman/config.lua", "edited", 1);
        put("files/save/ASET/Mods/Talisman/config.lua", "older", 2);
        put("files/save/ASET/Mods/Talisman/extra.lua", "older", 2);
        put("files/save/ASET/Mods/Cryptid/main.lua", "only here", 2);
        PortraitExternalStorage.move(app, true);
        check("a mod in both: Documents stays, whole", get(mods + "Talisman/config.lua") + get(mods + "Talisman/extra.lua"), "edited-");
        check("a mod only in the app moves", get(mods + "Cryptid/main.lua"), "only here");

        fresh();
        put("files/save/game/1/profile.jkr", "safe", 1);
        Os.refuse = true;
        try {
            PortraitExternalStorage.move(app, true);
            check("no links on this phone: an error", "none", "an error");
        } catch (IOException e) {
            check("no links on this phone: the save stays put", get("files/save/game/1/profile.jkr"), "safe");
        }

        fresh();
        Build.VERSION.SDK_INT = 29;
        Environment.access = false;
        check("Android 10: nothing to ask", state(), PortraitExternalStorage.READY);
    }

    // ── the launcher ──

    private static void install(String payload, File steam, File nested, File junk) throws IOException {
        PortraitInstaller installer = payload(payload);
        fresh();
        File target = base.resolve("files/save/portrait_launcher/game.love").toFile();
        File inner = base.resolve("files/save/portrait_launcher/inner.love").toFile();

        PortraitInstaller.Game apk = new PortraitInstaller.Game(nested, inner);
        check("an app with a game.love inside", apk.version, "1.0.1o");
        apk.close();
        check("its copy is cleaned up", inner.exists(), false);
        try {
            new PortraitInstaller.Game(junk, inner);
            check("another file is refused", "accepted", "refused");
        } catch (PortraitInstaller.NotUsable e) {
            check("another file is refused", e.version == null, true);
        }
        check("tested version", installer.isTested("1.0.1o") && !installer.isTested("1.1.0"), true);

        put("files/save/portrait_launcher/game.love", "the one installed before", 1);
        PortraitInstaller.Game game = new PortraitInstaller.Game(steam, inner);
        try {
            installer.build(game, new HashSet<String>(), target, percent -> { if (percent > 50) throw new IllegalStateException("phone died"); });
            check("cut short", "finished", "stopped");
        } catch (IllegalStateException e) {
            check("cut short: the old install stays", get("files/save/portrait_launcher/game.love"), "the one installed before");
            check("cut short: nothing half done left", tree("files/save/portrait_launcher"), "[files/save/portrait_launcher/game.love]");
        } finally {
            game.close();
        }

        // Steamodded
        PortraitExternalStorage.move(app, true);
        File mods = PortraitExternalStorage.modsFolder(app);
        File temporary = base.resolve("files/save/portrait_launcher/steamodded.zip").toFile();
        String at = "sdcard/Documents/Balatro/ASET/Mods/";
        check("Steamodded goes in", installer.installSteamodded(mods, temporary), true);
        check("in the mod folder", get(at + "Steamodded/version.lua"), "return 'test'");
        put(at + "Steamodded/config.lua", "the player's", 1);
        installer.installSteamodded(mods, temporary);
        check("the same version is not written again", get(at + "Steamodded/config.lua"), "the player's");
        put(at + "Steamodded/.portrait_bundle", "older", 1);
        installer.installSteamodded(mods, temporary);
        check("an older one of ours is replaced", get(at + "Steamodded/config.lua"), "-");
        PortraitExternalStorage.deleteTree(new File(mods, "Steamodded"));
        put(at + "smods-26.1002.0/version.lua", "x", 1);
        put(at + "smods-26.1002.0/src/core.lua", "x", 1);
        put(at + "smods-26.1002.0/lovely/core.toml", "x", 1);
        check("the player's own is left alone", installer.installSteamodded(mods, temporary), false);
        check("and not doubled", new File(mods, "Steamodded").exists(), false);

        // Saves
        String save = "sdcard/Documents/Balatro/game/save/";
        put(save + "1/profile.jkr", "before", 1);
        put(save + "1/save.jkr", "a run", 1);
        put(save + "2/profile.jkr", "second", 1);
        File zip = new File(junk.getParentFile(), "takeout.zip");
        PortraitInstaller.importSaves(zip, PortraitExternalStorage.savesFolder(app), PortraitExternalStorage.freshBackup());
        check("a Takeout save goes in", get(save + "1/profile.jkr") + "," + get(save + "1/meta.jkr"), "takeout,meta");
        check("without the old run", get(save + "1/save.jkr"), "-");
        check("other profiles stay", get(save + "2/profile.jkr"), "second");
        check("the old one is in backups", tree("sdcard/Documents/Balatro/backups").contains("1/save.jkr"), true);
        PortraitZip desktop = new PortraitZip(new File(junk.getParentFile(), "desktop.zip"));
        check("a zipped Steam folder", PortraitInstaller.findSaves(desktop).toString(),
                "{1/meta.jkr=Balatro/1/meta.jkr, 1/profile.jkr=Balatro/1/profile.jkr, 3/profile.jkr=Balatro/3/profile.jkr}");
        desktop.close();

        for (PortraitText text : new PortraitText[] {PortraitText.STORAGE_ASK, PortraitText.NO_GAME}) {
            check("text", text.get().length() > 20, true);
        }
        check("percent", PortraitText.INSTALLING.get("42").contains("42%"), true);
    }

    // ── Discord ──

    /** The web as the launcher sees it: an answer for each address, and who was shown the key. */
    private static final Map<String, Object> web = new HashMap<String, Object>();
    private static final List<String> asked = new ArrayList<String>();

    private static final class Answer extends HttpURLConnection {
        private final Map<String, String> sent = new HashMap<String, String>();

        Answer(URL url) { super(url); }

        @Override
        public void setRequestProperty(String name, String value) { sent.put(name, value); }

        private Object answer() { return web.containsKey(url.toString()) ? web.get(url.toString()) : "404"; }

        @Override
        public int getResponseCode() {
            asked.add(url.getHost() + " " + sent.get("Authorization"));
            return answer() instanceof byte[] ? 200 : answer().equals("404") ? 404 : 302;
        }

        @Override
        public String getHeaderField(String name) { return name.equals("Location") && answer() instanceof String ? (String) answer() : null; }

        @Override
        public InputStream getInputStream() { return new ByteArrayInputStream((byte[]) answer()); }

        @Override
        public void connect() {}

        @Override
        public void disconnect() {}

        @Override
        public boolean usingProxy() { return false; }
    }

    private static String choose(String text) throws Exception {
        put("chosen", text, 1);
        return choose(base.resolve("chosen").toFile());
    }

    /** What the player reads when it is refused, or "installed". The classes "come out" as a list of what went in. */
    private static String choose(File file) throws Exception {
        try {
            PortraitDiscord.install(file, app.files, "arm64-v8a", (jars, out) -> {
                StringBuilder all = new StringBuilder();
                for (File jar : jars) all.append(new String(Files.readAllBytes(jar.toPath()), "UTF-8")).append(';');
                Files.write(out.toPath(), all.toString().getBytes("UTF-8"));
            }, percent -> { });
            return "installed";
        } catch (PortraitDiscord.Refused e) {
            return e.getMessage();
        }
    }

    private static void discord(File aar) throws Exception {
        URL.setURLStreamHandlerFactory(protocol -> protocol.equals("https") ? new URLStreamHandler() {
            @Override
            protected URLConnection openConnection(URL url) { return new Answer(url); }
        } : null);
        fresh();
        File zip = new File(aar.getParentFile(), "DiscordSocialSdk-1.11.zip");
        String folder = "files/save/portrait_launcher";
        ApplicationInfo info = new ApplicationInfo();
        info.dataDir = base.toString();
        info.sourceDir = "/data/app/base.apk";
        info.nativeLibraryDir = "/data/app/lib/arm64";
        ClassLoader own = new PathClassLoader("", "", AndroidTest.class.getClassLoader());

        check("no Discord: the app's own classes", new PortraitComponents().instantiateClassLoader(own, info) == own, true);
        check("the zip from Discord", choose(zip), "installed");
        File inside = PortraitDiscord.folder(app.files);
        String at = folder + "/" + inside.getName() + "/";
        check("this phone's libraries, without the app's own, and the classes", Arrays.asList(sorted(inside)).toString(),
                "[discord.jar, libdiscord_partner_sdk.so, libhelper.so]");
        check("the right ones", get(at + "libdiscord_partner_sdk.so"), "libdiscord_partner_sdk.so for arm64-v8a");
        check("every jar goes through the converter", get(at + "discord.jar"), "jar 0;jar 1;");
        check("nothing else left", sorted(base.resolve(folder).toFile()).length, 1);
        boolean writable = false;
        for (File part : inside.listFiles()) writable |= Files.getPosixFilePermissions(part.toPath()).toString().contains("WRITE");
        check("read only, as Android 14 wants", writable, false);
        PathClassLoader both = (PathClassLoader) new PortraitComponents().instantiateClassLoader(own, info);
        check("the APK's classes come first", both.classes, "/data/app/base.apk:" + new File(inside, "discord.jar"));
        check("and its libraries", both.libraries, "/data/app/lib/arm64:" + inside);
        check("with Android above them", both.getParent() == own.getParent(), true);
        Activity game = new Activity();
        game.files = app.files;
        PortraitDiscord.attach(game);
        check("an SDK that does not work: the game goes on, and Diagnostics knows",
                String.valueOf(System.getProperty("BALATRO_DISCORD_ERROR")).contains("DiscordSocialSdkInit"), true);

        check("another file", choose("nothing of the kind"), PortraitText.DISCORD_NOT_IT.get());
        check("another zip", choose(new File(aar.getParentFile(), "takeout.zip")), PortraitText.DISCORD_NOT_IT.get());
        check("another app", choose(new File(aar.getParentFile(), "play.apk")), PortraitText.DISCORD_NOT_IT.get());
        check("refused: the one before stays", PortraitDiscord.isInstalled(app.files), true);
        check("and nothing half done", sorted(base.resolve(folder).toFile()).length, 1);
        PortraitDiscord.remove(app.files);
        check("turned off", tree(folder), "[]");
        check("the .aar itself", choose(aar), "installed");

        String url = "https://api.github.com/repos/someone/private/releases/assets/1";
        String env = "# mine\nexport BALATRO_DISCORD_SDK_URL=\"" + url + "\"\nBALATRO_DISCORD_SDK_TOKEN='secret-key'\r\n";
        check("no access", choose(env), PortraitText.DISCORD_NO_ACCESS.get(404));
        web.put(url, "https://files.example/sdk?signature=x");
        web.put("https://files.example/sdk?signature=x", Files.readAllBytes(aar.toPath()));
        asked.clear();
        PortraitDiscord.remove(app.files);
        check("through discord-sdk.env", choose(env), "installed");
        check("the key is for its own address alone", asked.toString(), "[api.github.com Bearer secret-key, files.example null]");
        boolean kept = false;
        try (Stream<Path> all = Files.walk(base.resolve("files"))) {
            for (Path path : (Iterable<Path>) all.filter(Files::isRegularFile)::iterator) {
                kept |= new String(Files.readAllBytes(path), "ISO-8859-1").contains("secret-key");
            }
        }
        check("the key is not kept", kept, false);
        StringBuilder sum = new StringBuilder();
        for (byte b : java.security.MessageDigest.getInstance("SHA-256").digest(Files.readAllBytes(aar.toPath()))) sum.append(String.format("%02X", b));
        check("the sum fits", choose(env + "export BALATRO_DISCORD_SDK_SHA256=" + sum), "installed");
        check("the sum does not", choose(env + "export BALATRO_DISCORD_SDK_SHA256=00"), PortraitText.DISCORD_OTHER_SDK.get());
        web.put(url, "http://files.example/sdk");
        check("never without https", choose(env), PortraitText.DISCORD_NO_ACCESS.get(302));
        check("the one before still stays", PortraitDiscord.isInstalled(app.files), true);

        File downloads = base.resolve("sdcard/Download").toFile();
        check("no Downloads to look in", PortraitDiscord.find(downloads) == null, true);
        put("sdcard/Download/Balatro.exe", "x", 9);
        put("sdcard/Download/DiscordSocialSdk-1.12.zip.crdownload", "half", 9);
        check("still downloading", PortraitDiscord.find(downloads) == null, true);
        put("sdcard/Download/discord-sdk.env", "x", 9);
        check("only the env file", PortraitDiscord.find(downloads).getName(), "discord-sdk.env");
        put("sdcard/Download/discord_partner_sdk.aar", "x", 1);
        put("sdcard/Download/DiscordSocialSdk-1.12.25943 (1).zip", "x", 2);
        check("the newest download", PortraitDiscord.find(downloads).getName(), "DiscordSocialSdk-1.12.25943 (1).zip");
    }

    private static String[] sorted(File folder) {
        String[] names = folder.list();
        Arrays.sort(names);
        return names;
    }
}
