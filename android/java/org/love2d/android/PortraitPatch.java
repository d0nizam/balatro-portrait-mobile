package org.love2d.android;

import java.io.IOException;
import java.util.ArrayList;
import java.util.List;

/**
 * Applies a unified diff the way tools/patches.py does: each hunk goes where its lines are,
 * nearest to the line it names, and failing that with up to FUZZ context lines left out at
 * its ends. tests/android_test.py holds the two to the same result.
 *
 * Text is one char per byte (ISO-8859-1), so nothing in it changes on the way.
 */
final class PortraitPatch {
    private static final int FUZZ = 2;

    private static final class Hunk {
        int start;
        final List<Character> tags = new ArrayList<Character>();
        final List<String> lines = new ArrayList<String>();
    }

    private PortraitPatch() {}

    static List<String> split(String text) {
        List<String> lines = new ArrayList<String>();
        int from = 0;
        while (from < text.length()) {
            int end = text.indexOf('\n', from);
            end = end < 0 ? text.length() : end + 1;
            lines.add(text.substring(from, end));
            from = end;
        }
        return lines;
    }

    private static List<Hunk> parse(String patch) {
        List<Hunk> hunks = new ArrayList<Hunk>();
        Hunk hunk = null;
        for (String line : split(patch)) {
            if (line.startsWith("@@ -")) {
                hunk = new Hunk();
                int end = 4;
                while (Character.isDigit(line.charAt(end))) end++;
                hunk.start = Integer.parseInt(line.substring(4, end));
                hunks.add(hunk);
            } else if (hunk != null) {
                if (line.charAt(0) == '\\') {
                    // "No newline at end of file", about the line before it.
                    int last = hunk.lines.size() - 1;
                    hunk.lines.set(last, chop(hunk.lines.get(last)));
                } else {
                    hunk.tags.add(line.charAt(0));
                    hunk.lines.add(line.substring(1));
                }
            }
        }
        return hunks;
    }

    private static String chop(String line) {
        return line.endsWith("\n") ? line.substring(0, line.length() - 1) : line;
    }

    static String apply(String name, String text, String patch) throws IOException {
        List<String> lines = split(text);
        int offset = 0;
        int floor = 0;
        int number = 0;
        for (Hunk hunk : parse(patch)) {
            number++;
            int found = -1;
            int named = 0;
            List<String> old = null;
            List<String> fresh = null;
            for (int fuzz = 0; fuzz <= FUZZ && found < 0; fuzz++) {
                int from = 0;
                int to = hunk.lines.size();
                while (from < fuzz && from < to && hunk.tags.get(from) == ' ') from++;
                for (int i = 0; i < fuzz && to > from && hunk.tags.get(to - 1) == ' '; i++) to--;
                old = new ArrayList<String>();
                fresh = new ArrayList<String>();
                for (int i = from; i < to; i++) {
                    char tag = hunk.tags.get(i);
                    if (tag != '+') old.add(hunk.lines.get(i));
                    if (tag != '-') fresh.add(hunk.lines.get(i));
                }
                named = hunk.start - 1 + from;
                found = find(lines, old, named + offset, floor);
            }
            if (found < 0) throw new IOException(name + ", hunk " + number + " (line " + hunk.start + ")");
            List<String> place = lines.subList(found, found + old.size());
            place.clear();
            place.addAll(fresh);
            offset = found - named + fresh.size() - old.size();
            floor = found + fresh.size();
        }
        StringBuilder out = new StringBuilder(text.length() + patch.length());
        for (String line : lines) out.append(line);
        return out.toString();
    }

    private static int find(List<String> lines, List<String> block, int expected, int floor) {
        int last = lines.size() - block.size();
        if (block.isEmpty()) return Math.min(Math.max(expected, floor), lines.size());
        for (int distance = 0; expected - distance >= floor || expected + distance <= last; distance++) {
            if (fits(lines, block, expected - distance, floor, last)) return expected - distance;
            if (fits(lines, block, expected + distance, floor, last)) return expected + distance;
        }
        return -1;
    }

    private static boolean fits(List<String> lines, List<String> block, int at, int floor, int last) {
        if (at < floor || at > last) return false;
        for (int i = 0; i < block.size(); i++) {
            if (!lines.get(at + i).equals(block.get(i))) return false;
        }
        return true;
    }
}
