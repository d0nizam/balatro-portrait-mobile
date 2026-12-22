package org.love2d.android;

import java.io.ByteArrayOutputStream;
import java.io.File;
import java.io.FileInputStream;
import java.io.FileOutputStream;
import java.io.IOException;
import java.io.InputStream;
import java.io.OutputStream;

/** Reading and writing whole files. */
final class PortraitFiles {
    private PortraitFiles() {}

    static void pump(InputStream in, OutputStream out) throws IOException {
        byte[] buffer = new byte[65536];
        int count;
        while ((count = in.read(buffer)) > 0) out.write(buffer, 0, count);
    }

    static byte[] read(InputStream in) throws IOException {
        try {
            ByteArrayOutputStream out = new ByteArrayOutputStream();
            pump(in, out);
            return out.toByteArray();
        } finally {
            in.close();
        }
    }

    static byte[] read(File file) throws IOException {
        return read(new FileInputStream(file));
    }

    /** The first bytes of a file, fewer when it is shorter. */
    static byte[] start(File file, int count) throws IOException {
        InputStream in = new FileInputStream(file);
        try {
            byte[] bytes = new byte[count];
            return java.util.Arrays.copyOf(bytes, Math.max(0, in.read(bytes)));
        } finally {
            in.close();
        }
    }

    /** Written under another name first, so a half-written file never has the real one. */
    static void write(InputStream in, File file) throws IOException {
        PortraitExternalStorage.mkdirs(file.getParentFile());
        File part = new File(file.getPath() + ".part");
        try {
            FileOutputStream out = new FileOutputStream(part);
            try {
                pump(in, out);
                out.getFD().sync();
            } finally {
                out.close();
            }
        } finally {
            in.close();
        }
        replace(part, file);
    }

    static void write(byte[] data, File file) throws IOException {
        write(new java.io.ByteArrayInputStream(data), file);
    }

    static void copy(File from, File to) throws IOException {
        long size = from.length();
        write(new FileInputStream(from), to);
        if (to.length() != size) throw new IOException("cannot copy " + from);
        // The date says which of two saves was played last.
        to.setLastModified(from.lastModified());
    }

    static void replace(File part, File file) throws IOException {
        if (part.renameTo(file)) return;
        if (!file.delete() || !part.renameTo(file)) throw new IOException("cannot write " + file);
    }

    /** Reports how much of a stream has been read. */
    static final class Counted extends InputStream {
        private final InputStream in;
        private final long size;
        private final PortraitInstaller.Progress progress;
        private long done;

        Counted(InputStream in, long size, PortraitInstaller.Progress progress) {
            this.in = in;
            this.size = size;
            this.progress = progress;
        }

        @Override
        public int read() throws IOException { return in.read(); }

        @Override
        public int read(byte[] buffer, int offset, int length) throws IOException {
            int count = in.read(buffer, offset, length);
            if (count > 0 && size > 0) {
                done += count;
                progress.at((int) Math.min(100, done * 100 / size));
            }
            return count;
        }

        @Override
        public void close() throws IOException { in.close(); }
    }
}
