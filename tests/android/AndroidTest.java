package org.love2d.android;

import android.app.Activity;
import android.content.Context;
import android.os.Build;
import android.os.Environment;
import android.system.Os;

import java.io.File;
import java.io.FileInputStream;
import java.io.IOException;
import java.io.InputStream;
import java.nio.file.Files;
import java.nio.file.Path;
import java.util.Arrays;
import java.util.HashSet;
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
        discord();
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

    private static String[] sorted(String folder) {
        String[] names = base.resolve(folder).toFile().list();
        Arrays.sort(names);
        return names;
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
        put("files/save/backups/before/1/profile.jkr", "replaced", 4);
        check("until then a file manager needs the app's own folder", PortraitExternalStorage.inDocuments(app), false);
        PortraitExternalStorage.move(app, true);
        check("moved", state(), PortraitExternalStorage.READY);
        check("nothing is left there but the links", PortraitExternalStorage.inDocuments(app) + Arrays.toString(sorted("files/save")), "true[ASET, game]");
        check("backups went along", get("sdcard/Documents/Balatro/backups/before/1/profile.jkr"), "replaced");
        check("the save is in Documents", get(save + "1/profile.jkr"), "played");
        check("and LOVE finds it at its own path", get("files/save/game/1/profile.jkr"), "played");
        check("mods are under Documents/Balatro/ASET/Mods", get(mods + "Steamodded/a.lua"), "mod");
        check("and Lovely finds them at its own path", get("files/save/ASET/Mods/Steamodded/a.lua"), "mod");

        put(save + "1/profile.jkr", "a week later", 12);
        Environment.access = false;
        check("access taken away: say so", state(), PortraitExternalStorage.LOST);
        PortraitExternalStorage.stayPrivate(app);
        check("played on without it: starts", state(), PortraitExternalStorage.READY);
        check("and the app's own folder is there again", PortraitExternalStorage.inDocuments(app), false);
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

        // The first launchers: the game played in app_process64, and the link stayed empty.
        String stray = "files/save/app_process64/";
        fresh();
        PortraitExternalStorage.move(app, true);
        put(stray + "1/profile.jkr", "played", 5);
        put(stray + "settings.jkr", "settings", 5);
        put("files/save/portrait_launcher/game.love", "installed", 5);
        PortraitExternalStorage.adopt(app);
        check("a save under the wrong name: move", state(), PortraitExternalStorage.MOVE);
        PortraitExternalStorage.move(app, true);
        check("it is in Documents, whole", tree("sdcard/Documents/Balatro/game"),
                "[sdcard/Documents/Balatro/game/save/1/profile.jkr, sdcard/Documents/Balatro/game/save/settings.jkr]");
        check("and LOVE finds it", get("files/save/game/1/profile.jkr"), "played");
        check("a file manager sees saves and mods, nothing else", Arrays.toString(sorted("files/save")), "[ASET, game]");
        check("the installed game went with the launcher's folder", get("files/portrait_launcher/game.love"), "installed");
        PortraitExternalStorage.adopt(app);
        check("once", state(), PortraitExternalStorage.READY);

        fresh();
        PortraitExternalStorage.move(app, true);
        put(save + "1/profile.jkr", "imported", 7);
        put(stray + "1/profile.jkr", "played", 5);
        PortraitExternalStorage.adopt(app);
        check("another save in Documents: ask", state(), PortraitExternalStorage.TWO_SAVES);

        for (boolean newer : new boolean[] {true, false}) {
            fresh();
            Environment.access = false;
            PortraitExternalStorage.stayPrivate(app);
            put("files/save/game/1/profile.jkr", "imported", 5);
            put(stray + "1/profile.jkr", "played", newer ? 7 : 3);
            PortraitExternalStorage.adopt(app);
            check("without access: the last one played", get("files/save/game/1/profile.jkr"), newer ? "played" : "imported");
            check("the other is in backups", Arrays.toString(sorted("files/save")) + sorted("files/save/backups").length, "[ASET, backups, game]1");
        }
    }

    // ── the launcher ──

    private static void install(String payload, File steam, File nested, File junk) throws IOException {
        PortraitInstaller installer = payload(payload);
        fresh();
        File target = base.resolve("files/portrait_launcher/game.love").toFile();
        File inner = base.resolve("files/portrait_launcher/inner.love").toFile();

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

        put("files/portrait_launcher/game.love", "the one installed before", 1);
        PortraitInstaller.Game game = new PortraitInstaller.Game(steam, inner);
        try {
            installer.build(game, new HashSet<String>(), target, percent -> { if (percent > 50) throw new IllegalStateException("phone died"); });
            check("cut short", "finished", "stopped");
        } catch (IllegalStateException e) {
            check("cut short: the old install stays", get("files/portrait_launcher/game.love"), "the one installed before");
            check("cut short: nothing half done left", tree("files/portrait_launcher"), "[files/portrait_launcher/game.love]");
        } finally {
            game.close();
        }

        // Steamodded
        PortraitExternalStorage.move(app, true);
        File mods = PortraitExternalStorage.modsFolder(app);
        File temporary = base.resolve("files/portrait_launcher/steamodded.zip").toFile();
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
        PortraitInstaller.importSaves(zip, PortraitExternalStorage.savesFolder(app), PortraitExternalStorage.freshBackup(app));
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

    private static void discord() {
        ClassLoader without = new ClassLoader(null) {};
        check("an APK without Discord", PortraitDiscord.isInside(without), false);
        Activity game = new Activity();
        game.loader = without;
        PortraitDiscord.attach(game);
        check("the game starts, and there is nothing to report", System.getProperty("BALATRO_DISCORD_ERROR") == null, true);
        game.loader = AndroidTest.class.getClassLoader();
        PortraitDiscord.attach(game);
        check("the SDK gets the game's activity", com.discord.socialsdk.DiscordSocialSdkInit.got == game, true);
        com.discord.socialsdk.DiscordSocialSdkInit.broken = true;
        PortraitDiscord.attach(game);
        check("an SDK that does not work: the game goes on, and Diagnostics knows",
                System.getProperty("BALATRO_DISCORD_ERROR"), "java.lang.UnsatisfiedLinkError: no library");
    }
}
