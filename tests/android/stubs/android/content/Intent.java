package android.content;

public class Intent {
    public static final int FLAG_ACTIVITY_NEW_TASK = 1;
    public static final int FLAG_ACTIVITY_CLEAR_TASK = 2;

    public Intent setClassName(Context context, String name) { return this; }

    public Intent addFlags(int flags) { return this; }
}
