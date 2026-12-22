package org.love2d.android;

import java.io.ByteArrayInputStream;
import java.io.Closeable;
import java.io.EOFException;
import java.io.File;
import java.io.IOException;
import java.io.InputStream;
import java.io.RandomAccessFile;
import java.util.LinkedHashMap;
import java.util.Map;
import java.util.Set;
import java.util.zip.CRC32;
import java.util.zip.Inflater;
import java.util.zip.InflaterInputStream;

/**
 * Reads a zip from its central directory, also one with a program in front of it: Steam's
 * Balatro.exe is LÖVE with the game's zip after it, which Android's own ZipFile refuses.
 */
final class PortraitZip implements Closeable {
    private static final class Entry {
        long offset;
        long packed;
        long size;
        long crc;
        int method;
    }

    private final RandomAccessFile file;
    private final Map<String, Entry> entries = new LinkedHashMap<String, Entry>();
    private long shift;

    PortraitZip(File path) throws IOException {
        file = new RandomAccessFile(path, "r");
        try {
            readDirectory();
        } catch (IOException e) {
            file.close();
            throw e;
        }
    }

    private void readDirectory() throws IOException {
        long length = file.length();
        byte[] tail = new byte[(int) Math.min(length, 22 + 65535)];
        file.seek(length - tail.length);
        file.readFully(tail);
        int end = tail.length - 22;
        while (end >= 0 && u32(tail, end) != 0x06054b50L) end--;
        if (end < 0) throw new IOException("not a zip");
        int count = u16(tail, end + 10);
        long size = u32(tail, end + 12);
        long start = u32(tail, end + 16);
        // Offsets count from the start of the zip, wherever that is in the file.
        shift = length - tail.length + end - size - start;
        if (shift < 0 || size > Integer.MAX_VALUE) throw new IOException("damaged zip");

        byte[] directory = new byte[(int) size];
        file.seek(start + shift);
        file.readFully(directory);
        int at = 0;
        for (int i = 0; i < count; i++) {
            if (at + 46 > directory.length || u32(directory, at) != 0x02014b50L) throw new IOException("damaged zip");
            Entry entry = new Entry();
            entry.method = u16(directory, at + 10);
            entry.crc = u32(directory, at + 16);
            entry.packed = u32(directory, at + 20);
            entry.size = u32(directory, at + 24);
            entry.offset = u32(directory, at + 42);
            int nameLength = u16(directory, at + 28);
            String name = new String(directory, at + 46, nameLength, "UTF-8").replace('\\', '/');
            if (!name.endsWith("/")) entries.put(name, entry);
            at += 46 + nameLength + u16(directory, at + 30) + u16(directory, at + 32);
        }
    }

    Set<String> names() { return entries.keySet(); }

    boolean has(String name) { return entries.containsKey(name); }

    long size(String name) { return entries.get(name).size; }

    /** The entry's bytes, checked against its CRC. */
    byte[] read(String name) throws IOException {
        Entry entry = entries.get(name);
        if (entry == null) throw new IOException("no " + name);
        if (entry.size > 256L << 20) throw new IOException(name + " is too big");
        byte[] data = new byte[(int) entry.size];
        InputStream in = open(entry);
        int done = 0;
        while (done < data.length) {
            int count = in.read(data, done, data.length - done);
            if (count < 0) throw new EOFException(name);
            done += count;
        }
        CRC32 crc = new CRC32();
        crc.update(data);
        if (crc.getValue() != entry.crc) throw new IOException(name + " is damaged");
        return data;
    }

    InputStream open(String name) throws IOException {
        Entry entry = entries.get(name);
        if (entry == null) throw new IOException("no " + name);
        return open(entry);
    }

    private InputStream open(Entry entry) throws IOException {
        byte[] header = new byte[30];
        file.seek(entry.offset + shift);
        file.readFully(header);
        if (u32(header, 0) != 0x04034b50L) throw new IOException("damaged zip");
        long start = entry.offset + shift + 30 + u16(header, 26) + u16(header, 28);
        InputStream raw = new Part(start, entry.packed);
        if (entry.method == 0) return raw;
        if (entry.method == 8) {
            // A raw deflate stream may end a byte short of what Inflater wants to see.
            return new InflaterInputStream(new java.io.SequenceInputStream(raw, new ByteArrayInputStream(new byte[1])),
                    new Inflater(true), 65536);
        }
        throw new IOException("zip method " + entry.method);
    }

    private final class Part extends InputStream {
        private long at;
        private long left;

        Part(long start, long length) {
            at = start;
            left = length;
        }

        @Override
        public int read() throws IOException {
            byte[] one = new byte[1];
            return read(one, 0, 1) < 0 ? -1 : one[0] & 255;
        }

        @Override
        public int read(byte[] buffer, int offset, int length) throws IOException {
            if (left <= 0) return -1;
            file.seek(at);
            int count = file.read(buffer, offset, (int) Math.min(length, left));
            if (count < 0) throw new EOFException();
            at += count;
            left -= count;
            return count;
        }
    }

    @Override
    public void close() throws IOException { file.close(); }

    private static int u16(byte[] b, int at) { return (b[at] & 255) | (b[at + 1] & 255) << 8; }

    private static long u32(byte[] b, int at) { return (u16(b, at) | (long) u16(b, at + 2) << 16) & 0xffffffffL; }
}
