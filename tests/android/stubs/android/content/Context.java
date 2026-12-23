package android.content;

import java.io.File;

public class Context {
    public File files;
    public ClassLoader loader;

    public File getFilesDir() { return files; }

    public ClassLoader getClassLoader() { return loader; }

    public void startActivity(Intent intent) {}
}
