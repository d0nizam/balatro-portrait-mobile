package android.content;

import java.io.File;

public class Context {
    public File files;

    public File getFilesDir() { return files; }

    public ClassLoader getClassLoader() { return Context.class.getClassLoader(); }

    public void startActivity(Intent intent) {}
}
