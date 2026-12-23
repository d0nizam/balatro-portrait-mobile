package org.love2d.android;

import java.io.BufferedOutputStream;
import java.io.BufferedReader;
import java.io.File;
import java.io.FileOutputStream;
import java.io.IOException;
import java.io.InputStream;
import java.io.InputStreamReader;
import java.util.ArrayList;
import java.util.HashMap;
import java.util.HashSet;
import java.util.List;
import java.util.Map;
import java.util.Set;
import java.util.regex.Matcher;
import java.util.regex.Pattern;
import java.util.zip.CRC32;
import java.util.zip.ZipEntry;
import java.util.zip.ZipOutputStream;

/**
 * Makes the portrait game on the phone from the player's own copy, as build.py does on a PC:
 * the game's files, patches/, our own Lua and, when chosen, Readabletro. The payload
 * (tools/launcher_payload.py) holds everything but the game.
 */
final class PortraitInstaller {
    /** The files under assets/portrait, or a folder of them in the tests. */
    interface Payload {
        InputStream open(String name) throws IOException;
    }

    interface Progress {
        void at(int percent);
    }

    /** A file that is not Balatro, or one the patches do not fit. */
    static final class NotUsable extends IOException {
        /** The game's version, or null when this is no Balatro at all. */
        final String version;

        NotUsable(String message, String version) {
            super(message);
            this.version = version;
        }
    }

    // Files only the mobile game has. The code the patches give never loads them.
    private static final String[] MOBILE_ONLY = {"engine/load_manager.lua", "engine/platform.lua"};

    /** A copy of the game: Balatro.exe, Balatro.love, or an APK with the game in its assets. */
    static final class Game implements java.io.Closeable {
        final PortraitZip zip;
        final String prefix;
        final String version;
        final boolean mobile;
        private final File inner;

        /** `inner` is where the game.love of an APK goes for as long as this is open. */
        Game(File file, File inner) throws IOException {
            PortraitZip found;
            try {
                found = new PortraitZip(file);
            } catch (IOException e) {
                throw new NotUsable(e.getMessage(), null);
            }
            File unpacked = null;
            if (!found.has("main.lua") && !found.has("assets/main.lua") && found.has("assets/game.love")) {
                try {
                    PortraitFiles.write(found.open("assets/game.love"), inner);
                } finally {
                    found.close();
                }
                unpacked = inner;
                found = new PortraitZip(inner);
            }
            zip = found;
            this.inner = unpacked;
            prefix = zip.has("main.lua") ? "" : "assets/";
            if (!zip.has(prefix + "main.lua") || !zip.has(prefix + "version.jkr") || !zip.has(prefix + "game.lua")) {
                close();
                throw new NotUsable("no game inside", null);
            }
            String about = new String(zip.read(prefix + "version.jkr"), "UTF-8").replace("\r\n", "\n");
            String[] lines = about.split("\n");
            version = lines.length > 1 ? lines[1].trim() : "?";
            mobile = about.contains("PROD_mobile");
        }

        @Override
        public void close() throws IOException {
            zip.close();
            if (inner != null) inner.delete();
        }
    }

    private final Payload payload;

    PortraitInstaller(Payload payload) { this.payload = payload; }

    byte[] read(String name) throws IOException { return PortraitFiles.read(payload.open(name)); }

    private String text(String name) throws IOException { return new String(read(name), "ISO-8859-1"); }

    List<String> lines(String name) throws IOException {
        List<String> lines = new ArrayList<String>();
        BufferedReader in = new BufferedReader(new InputStreamReader(payload.open(name), "UTF-8"));
        try {
            for (String line = in.readLine(); line != null; line = in.readLine()) {
                if (line.length() > 0) lines.add(line);
            }
        } finally {
            in.close();
        }
        return lines;
    }

    /** Changes with every release of the launcher that installs something else. */
    String version() throws IOException { return lines("version.txt").get(0); }

    boolean isTested(String gameVersion) throws IOException { return lines("tested.txt").contains(gameVersion); }

    private static boolean belongs(String name) {
        if (name.startsWith("resources/") || name.startsWith("localization/")) return true;
        for (String skip : MOBILE_ONLY) if (name.equals(skip)) return false;
        return name.equals("version.jkr") || name.endsWith(".lua") && !name.startsWith("META-INF/");
    }

    /** The whole portrait game as one .love at `target`. What was there stays until this one is done. */
    void build(Game game, Set<String> options, File target, Progress progress) throws IOException {
        Map<String, String> patches = new HashMap<String, String>();
        String set = game.mobile ? "patches/mobile/" : "patches/steam/";
        for (String name : lines(set + "index.txt")) patches.put(name, set + name + ".patch");

        // dest -> asset, for files of our own that join the game or stand in for one of its files
        Map<String, String> own = new HashMap<String, String>();
        for (String line : lines("files.txt")) {
            String[] part = line.split("\t");
            if (part[0].equals("-") || options.contains(part[0])) own.put(part[1], part[2]);
        }
        Map<String, List<String[]>> rules = new HashMap<String, List<String[]>>();
        for (String line : lines("rules.txt")) {
            String[] part = line.split("\t");
            if (!part[0].equals("-") && !options.contains(part[0])) continue;
            if (!rules.containsKey(part[1])) rules.put(part[1], new ArrayList<String[]>());
            rules.get(part[1]).add(new String[] {part[2], text("rules/" + part[3] + ".find"), text("rules/" + part[3] + ".put")});
        }

        List<String> names = new ArrayList<String>();
        long total = 1;
        Set<String> present = new HashSet<String>();
        for (String name : game.zip.names()) {
            if (!name.startsWith(game.prefix) || !belongs(name.substring(game.prefix.length()))) continue;
            names.add(name);
            present.add(name.substring(game.prefix.length()));
            total += game.zip.size(name);
        }
        for (String name : patches.keySet()) {
            if (!present.contains(name)) throw new NotUsable(name + " is missing", game.version);
        }

        PortraitExternalStorage.mkdirs(target.getParentFile());
        File part = new File(target.getPath() + ".part");
        FileOutputStream file = new FileOutputStream(part);
        boolean finished = false;
        try {
            ZipOutputStream out = new ZipOutputStream(new BufferedOutputStream(file, 1 << 16));
            out.setLevel(1);
            long done = 0;
            for (String name : names) {
                String dest = name.substring(game.prefix.length());
                done += game.zip.size(name);
                if (own.containsKey(dest)) continue;
                byte[] data = game.zip.read(name);
                if (patches.containsKey(dest) || rules.containsKey(dest)
                        || dest.endsWith(".lua") || dest.equals("version.jkr")) {
                    String code = new String(data, "ISO-8859-1").replace("\r\n", "\n");
                    if (patches.containsKey(dest)) {
                        try {
                            code = PortraitPatch.apply(dest, code, text(patches.get(dest)));
                        } catch (IOException e) {
                            throw new NotUsable(e.getMessage(), game.version);
                        }
                    }
                    if (rules.containsKey(dest)) code = rewrite(code, rules.get(dest));
                    data = code.getBytes("ISO-8859-1");
                }
                put(out, dest, data);
                progress.at((int) (done * 95 / total));
            }
            for (Map.Entry<String, String> entry : own.entrySet()) put(out, entry.getKey(), read(entry.getValue()));
            out.finish();
            out.flush();
            file.getFD().sync();
            finished = true;
        } finally {
            file.close();
            if (!finished) part.delete();
        }
        PortraitFiles.replace(part, target);
        progress.at(100);
    }

    private static String rewrite(String code, List<String[]> rules) {
        for (String[] rule : rules) {
            String how = rule[0];
            String find = rule[1];
            String put = rule[2];
            // "all" is every place. The other two skip a file that has the change already.
            if (!how.equals("all") && code.contains(put)) continue;
            if (how.equals("first")) {
                int at = code.indexOf(find);
                if (at >= 0) code = code.substring(0, at) + put + code.substring(at + find.length());
            } else {
                code = code.replace(find, put);
            }
        }
        return code;
    }

    private static void put(ZipOutputStream out, String name, byte[] data) throws IOException {
        ZipEntry entry = new ZipEntry(name);
        if (name.endsWith(".png") || name.endsWith(".ogg")) {
            // Packed already.
            CRC32 crc = new CRC32();
            crc.update(data);
            entry.setMethod(ZipEntry.STORED);
            entry.setSize(data.length);
            entry.setCompressedSize(data.length);
            entry.setCrc(crc.getValue());
        }
        out.putNextEntry(entry);
        out.write(data);
        out.closeEntry();
    }

    // ── Steamodded ──

    private static final String STAMP = ".portrait_bundle";

    String steamodded() throws IOException { return lines("steamodded.txt").get(0); }

    /** False when the player has a Steamodded of their own there, which is left alone. */
    boolean installSteamodded(File mods, File temporary) throws IOException {
        File folder = new File(mods, "Steamodded");
        File stamp = new File(folder, STAMP);
        File[] installed = mods.listFiles();
        if (installed != null) {
            for (File mod : installed) {
                boolean ours = mod.equals(folder) && stamp.isFile();
                if (!ours && isSteamodded(mod)) return false;
            }
        }
        String version = steamodded();
        if (stamp.isFile() && new String(PortraitFiles.read(stamp), "UTF-8").equals(version)) return true;
        PortraitFiles.write(payload.open("steamodded.zip"), temporary);
        File fresh = new File(mods, ".Steamodded.part");
        PortraitExternalStorage.deleteTree(fresh);
        PortraitZip zip = new PortraitZip(temporary);
        try {
            for (String name : zip.names()) PortraitFiles.write(zip.open(name), new File(fresh, safe(name)));
        } finally {
            zip.close();
            temporary.delete();
        }
        PortraitFiles.write(version.getBytes("UTF-8"), new File(fresh, STAMP));
        PortraitExternalStorage.deleteTree(folder);
        if (!fresh.renameTo(folder)) throw new IOException("cannot write " + folder);
        return true;
    }

    /** Steamodded's own files, whatever its folder is called: a release zip has smods-<version>. */
    static boolean hasSteamodded(File mods) {
        File[] installed = mods.listFiles();
        if (installed != null) for (File mod : installed) if (isSteamodded(mod)) return true;
        return false;
    }

    private static boolean isSteamodded(File mod) {
        return new File(mod, "src/core.lua").isFile() && new File(mod, "lovely").isDirectory()
                && new File(mod, "version.lua").isFile();
    }

    private static String safe(String name) throws IOException {
        if (name.startsWith("/") || ("/" + name + "/").contains("/../")) throw new IOException("bad name " + name);
        return name;
    }

    // ── saves ──

    // Takeout: ".../1-profile.jkr/Data.bin". Steam: ".../1/profile.jkr".
    private static final Pattern SAVE = Pattern.compile(
            "(?:^|/)([1-3])(?:-(meta|profile|unlock_notify)\\.jkr/Data\\.bin|/(meta|profile|unlock_notify)\\.jkr)$",
            Pattern.CASE_INSENSITIVE);

    /** The save files in a zip, "1/profile.jkr" -> name in the zip. The run in progress is left out, as in build.py. */
    static Map<String, String> findSaves(PortraitZip zip) {
        Map<String, String> found = new java.util.TreeMap<String, String>();
        for (String name : zip.names()) {
            Matcher match = SAVE.matcher(name);
            if (!match.find()) continue;
            String kind = match.group(2) != null ? match.group(2) : match.group(3);
            found.put(match.group(1) + "/" + kind.toLowerCase(java.util.Locale.ROOT) + ".jkr", name);
        }
        return found;
    }

    /** Puts the saves of a zip in place. A slot that had one goes to `backup` first. */
    static void importSaves(File file, File saves, File backup) throws IOException {
        PortraitZip zip = new PortraitZip(file);
        try {
            Map<String, String> found = findSaves(zip);
            Set<String> slots = new HashSet<String>();
            for (String name : found.keySet()) slots.add(name.substring(0, 1));
            for (String slot : slots) {
                File old = new File(saves, slot);
                if (!old.isDirectory()) continue;
                PortraitExternalStorage.copyTree(old, new File(backup, slot), false);
                // A run in progress belongs to the old profile.
                new File(old, "save.jkr").delete();
            }
            for (Map.Entry<String, String> entry : found.entrySet()) {
                PortraitFiles.write(zip.read(entry.getValue()), new File(saves, entry.getKey()));
            }
        } finally {
            zip.close();
        }
    }
}
