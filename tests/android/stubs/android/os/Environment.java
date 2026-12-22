package android.os;

public class Environment {
    public static boolean access;
    public static java.io.File shared;

    public static boolean isExternalStorageManager() { return access; }

    public static java.io.File getExternalStorageDirectory() { return shared; }
}
