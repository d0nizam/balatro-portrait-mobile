package android.system;

import java.io.IOException;
import java.nio.file.Files;
import java.nio.file.LinkOption;
import java.nio.file.Path;
import java.nio.file.Paths;

public class Os {
    public static boolean refuse;

    public static StructStat lstat(String name) throws IOException {
        Path path = Paths.get(name);
        if (!Files.exists(path, LinkOption.NOFOLLOW_LINKS)) throw new IOException("ENOENT");
        StructStat stat = new StructStat();
        stat.st_mode = Files.isSymbolicLink(path) ? 1 : 0;
        return stat;
    }

    public static void setenv(String name, String value, boolean overwrite) { System.setProperty(name, value); }

    public static void symlink(String target, String link) throws IOException {
        if (refuse) throw new IOException("EPERM");
        Files.createSymbolicLink(Paths.get(link), Paths.get(target));
    }
}
