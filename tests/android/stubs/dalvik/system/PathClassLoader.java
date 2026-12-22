package dalvik.system;

public class PathClassLoader extends ClassLoader {
    public final String classes;
    public final String libraries;

    public PathClassLoader(String classes, String libraries, ClassLoader parent) {
        super(parent);
        this.classes = classes;
        this.libraries = libraries;
    }
}
