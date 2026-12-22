package android.app;

public class AppComponentFactory {
    public ClassLoader instantiateClassLoader(ClassLoader own, android.content.pm.ApplicationInfo app) { return own; }
}
