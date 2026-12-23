package org.love2d.android;

import android.app.Activity;
import android.app.ActivityManager;
import android.content.Context;
import android.content.Intent;
import android.content.pm.PackageInfo;
import android.content.pm.PackageManager;
import android.content.pm.ShortcutInfo;
import android.content.pm.ShortcutManager;
import android.content.res.ColorStateList;
import android.database.Cursor;
import android.graphics.Color;
import android.graphics.Typeface;
import android.graphics.drawable.GradientDrawable;
import android.graphics.drawable.Icon;
import android.graphics.drawable.RippleDrawable;
import android.net.Uri;
import android.os.Build;
import android.os.Bundle;
import android.os.Environment;
import android.os.Handler;
import android.os.Looper;
import android.os.Process;
import android.os.SystemClock;
import android.os.storage.StorageManager;
import android.os.storage.StorageVolume;
import android.provider.OpenableColumns;
import android.view.Gravity;
import android.view.View;
import android.view.ViewGroup;
import android.view.WindowManager;
import android.widget.CompoundButton;
import android.widget.LinearLayout;
import android.widget.ProgressBar;
import android.widget.RadioButton;
import android.widget.ScrollView;
import android.widget.Switch;
import android.widget.TextView;
import android.widget.Toast;

import java.io.File;
import java.io.FileInputStream;
import java.io.FileOutputStream;
import java.io.IOException;
import java.io.InputStream;
import java.io.OutputStream;
import java.util.ArrayList;
import java.util.Collections;
import java.util.HashSet;
import java.util.List;
import java.util.Locale;
import java.util.Map;
import java.util.Properties;
import java.util.Set;
import java.util.regex.Pattern;

/**
 * The launcher: finds the player's Balatro on the phone, installs the portrait game from it
 * and opens it. It shows up the first time, after an update of the app or of the game, and
 * when something is wrong; otherwise the app icon goes straight into the game. Holding the
 * icon offers it any other time.
 *
 * It has a process of its own, and the game's starts after it: a Steamodded put in place
 * here is on from the next start, also when the game was open.
 */
public class PortraitLauncher extends Activity {
    /** Balatro from Google Play, and Lovely Mobile Maker's app with the Steam game in it. */
    private static final String[] PACKAGES = {"com.playstack.balatro.android", "systems.shorty.lmm"};
    /** Folders further in than this are an app's own, not where a person puts a file. */
    private static final int DEEP = 6;
    /** Photo.jpg and the like. Asking Android what each of ten thousand files is takes seconds. */
    private static final Pattern FILE = Pattern.compile(".*\\.[a-z][a-z0-9]{2,3}");
    private static final int PICK_GAME = 1;
    private static final int PICK_SAVE = 2;

    private static final int BACKGROUND = Color.rgb(27, 36, 41);
    private static final int CARD = Color.rgb(40, 52, 59);
    private static final int TEXT = Color.rgb(240, 244, 246);
    private static final int MUTED = Color.rgb(170, 184, 191);
    private static final int RED = Color.rgb(214, 73, 62);
    private static final int BLUE = Color.rgb(29, 122, 189);
    private static final int LINE = Color.rgb(84, 100, 109);

    /** A copy of the game on this phone. */
    private static final class Source {
        final String id;
        final File file;
        final String stamp;
        String version;
        String error;

        Source(String id, File file, String stamp) {
            this.id = id;
            this.file = file;
            this.stamp = stamp;
        }

        String label() {
            return id.startsWith("package:" + PACKAGES[0]) ? PortraitText.FROM_PLAY.get(version)
                    : PortraitText.FROM_FILE.get(version, id.substring(id.lastIndexOf('/') + 1).replace("package:", ""));
        }
    }

    private final Handler handler = new Handler(Looper.getMainLooper());
    private PortraitInstaller installer;
    private Properties settings;
    private List<Source> sources = new ArrayList<Source>();
    private Source chosen;
    private String version = "";
    private boolean noSteamodded;
    private boolean saveChosen;
    private boolean busy;
    private boolean front;
    /** The game is ready, and the player in another app. */
    private boolean openLater;
    /** A file chosen while something else was running, as when Android rebuilt this screen meanwhile. */
    private Intent waiting;
    private int waitingFor;

    private LinearLayout games;
    private Switch readabletro;
    private Switch crt;
    private Switch steamodded;
    private TextView gameText;
    private TextView saveText;
    private TextView message;
    private TextView allow;
    private TextView chooseGame;
    private TextView chooseSave;
    private TextView install;
    private TextView play;
    private ProgressBar progress;

    // ── what is installed ──

    /** Its own folder, never shared and never in a backup. */
    private static File home(Context context) { return PortraitExternalStorage.launcher(context); }

    private static File game(Context context) { return new File(home(context), "game.love"); }

    private static PortraitInstaller installer(final Context context) {
        return new PortraitInstaller(new PortraitInstaller.Payload() {
            @Override
            public InputStream open(String name) throws IOException {
                return context.getAssets().open("portrait/" + name);
            }
        });
    }

    private static Properties load(Context context) {
        Properties settings = new Properties();
        try {
            InputStream in = new FileInputStream(new File(home(context), "installed.properties"));
            try {
                settings.load(in);
            } finally {
                in.close();
            }
        } catch (IOException e) {
            // Nothing installed yet.
        }
        // A file chosen by hand moved with this folder (PortraitExternalStorage.adopt).
        settings.setProperty("source", settings.getProperty("source", "").replace("/save/portrait_launcher/", "/portrait_launcher/"));
        return settings;
    }

    private void store() throws IOException {
        PortraitExternalStorage.mkdirs(home(this));
        // launcher/conf.lua goes to that folder from this one.
        PortraitExternalStorage.mkdirs(PortraitExternalStorage.saveRoot(this));
        OutputStream out = new FileOutputStream(new File(home(this), "installed.properties"));
        try {
            settings.store(out, null);
        } finally {
            out.close();
        }
    }

    /** False in an APK that build.py made with the game inside, and when all is installed and nobody asked for it. */
    static boolean wanted(Context context, boolean asked) {
        String version;
        try {
            version = installer(context).version();
        } catch (IOException e) {
            return false;
        }
        if (asked || !game(context).isFile()) return true;
        Properties settings = load(context);
        String id = settings.getProperty("source", "");
        String stamp = settings.getProperty("stamp", "");
        if (id.startsWith("package:")) {
            Source now = fromPackage(context, id.substring(8));
            if (now != null) stamp = now.stamp;
        }
        String state = version + " " + stamp;
        return !state.equals(settings.getProperty("installed")) && !state.equals(settings.getProperty("refused"));
    }

    // ── finding the game ──

    private static Source fromPackage(Context context, String name) {
        try {
            PackageInfo info = context.getPackageManager().getPackageInfo(name, 0);
            return new Source("package:" + name, new File(info.applicationInfo.sourceDir), String.valueOf(info.lastUpdateTime));
        } catch (PackageManager.NameNotFoundException e) {
            return null;
        }
    }

    private static Source fromFile(File file) {
        return new Source("file:" + file.getPath(), file, file.length() + "-" + file.lastModified());
    }

    /** The copy that the game was installed from, or null when it is gone. */
    private Source last() {
        String id = settings.getProperty("source", "");
        if (id.startsWith("package:")) return fromPackage(this, id.substring(8));
        File file = new File(id.replaceFirst("^file:", ""));
        return file.isFile() ? fromFile(file) : null;
    }

    private List<Source> find() {
        List<Source> found = new ArrayList<Source>();
        for (String name : PACKAGES) {
            Source source = fromPackage(this, name);
            if (source != null) found.add(source);
        }
        File picked = picked();
        if (picked != null) found.add(fromFile(picked));
        scan(Environment.getExternalStorageDirectory(), 0, found);
        if (PortraitExternalStorage.hasAccess()) {
            for (StorageVolume card : getSystemService(StorageManager.class).getStorageVolumes()) {
                if (!card.isPrimary() && card.getDirectory() != null) scan(card.getDirectory(), 0, found);
            }
        }
        List<Source> usable = new ArrayList<Source>();
        Set<Long> sizes = new HashSet<Long>();
        // The same size is the same copy, as the file chosen by hand and where it came from.
        for (Source source : found) if (!sizes.contains(source.file.length()) && check(source)) {
            usable.add(source);
            sizes.add(source.file.length());
        }
        return usable;
    }

    /** Balatro.exe and Balatro.love, also as "Balatro (1).exe". Without access to all files Android shows none. */
    private static void scan(File folder, int depth, List<Source> found) {
        File[] files = folder.listFiles();
        if (files == null) return;
        for (File file : files) {
            String name = file.getName().toLowerCase(Locale.ROOT);
            if (name.startsWith("balatro") && (name.endsWith(".exe") || name.endsWith(".love"))) {
                found.add(fromFile(file));
            } else if (depth < DEEP && !name.startsWith(".") && !(depth == 0 && name.equals("android"))
                    && !FILE.matcher(name).matches() && file.isDirectory()) {
                scan(file, depth + 1, found);
            }
        }
    }

    private boolean check(Source source) {
        try {
            PortraitInstaller.Game game = new PortraitInstaller.Game(source.file, inner());
            try {
                source.version = game.version;
            } finally {
                game.close();
            }
            return true;
        } catch (IOException e) {
            source.error = e.getMessage();
            return false;
        }
    }

    private File inner() { return new File(home(this), "inner.love"); }

    private File pickedFolder() { return new File(home(this), "picked"); }

    /** The file chosen by hand, kept for the next update of the app. */
    private File picked() {
        File[] files = pickedFolder().listFiles();
        if (files != null) for (File file : files) if (!file.getName().endsWith(".part")) return file;
        return null;
    }

    private File saveFile() { return new File(home(this), "save.zip"); }

    // ── screen ──

    @Override
    protected void onCreate(Bundle state) {
        super.onCreate(state);
        installer = installer(this);
        settings = load(this);
        try {
            version = installer.version();
        } catch (IOException e) {
            PortraitExternalStorage.warn("launcher", e);
        }
        saveFile().delete();
        setContentView(screen());
        look(game(this).isFile() && !getIntent().getBooleanExtra(PortraitStorageGate.LAUNCHER, false));
        offer();
    }

    @Override
    protected void onResume() {
        super.onResume();
        front = true;
        if (openLater) open();
    }

    @Override
    protected void onPause() {
        super.onPause();
        front = false;
    }

    /** What holding the app icon shows: this screen, for when the icon goes straight into the game. */
    private void offer() {
        if (Build.VERSION.SDK_INT < 25) return;
        Intent open = new Intent(Intent.ACTION_MAIN).setClassName(this, "org.love2d.android.PortraitStorageGate")
                .putExtra(PortraitStorageGate.LAUNCHER, true);
        try {
            getSystemService(ShortcutManager.class).setDynamicShortcuts(Collections.singletonList(
                    new ShortcutInfo.Builder(this, "launcher").setShortLabel("Launcher").setIntent(open)
                            .setIcon(Icon.createWithResource(this, getApplicationInfo().icon)).build()));
        } catch (RuntimeException e) {
            PortraitExternalStorage.warn("launcher", e);
        }
    }

    private int dp(float value) { return Math.round(value * getResources().getDisplayMetrics().density); }

    private View screen() {
        getWindow().setStatusBarColor(BACKGROUND);
        getWindow().setNavigationBarColor(BACKGROUND);
        LinearLayout page = column();
        page.setPadding(dp(20), dp(28), dp(20), dp(24));

        TextView title = label("Balatro Launcher", 28, TEXT);
        title.setTypeface(Typeface.DEFAULT_BOLD);
        page.addView(title);
        String shown = "";
        try {
            shown = installer.lines("version.txt").get(1);
        } catch (IOException e) {
            PortraitExternalStorage.warn("launcher", e);
        }
        page.addView(label(shown, 14, MUTED));

        LinearLayout game = card(page, PortraitText.GAME);
        gameText = label(PortraitText.LOOKING.get(), 16, TEXT);
        game.addView(gameText);
        games = column();
        game.addView(games);
        allow = button(PortraitText.ALLOW, BLUE, new View.OnClickListener() {
            @Override
            public void onClick(View view) {
                startActivity(new Intent().setClassName(PortraitLauncher.this, "org.love2d.android.PortraitStorageGate")
                        .putExtra(PortraitStorageGate.LAUNCHER, true).putExtra(PortraitStorageGate.ALLOW_FILES, true));
                finish();
            }
        });
        game.addView(allow, spaced(12));
        chooseGame = button(PortraitText.CHOOSE_GAME, CARD, new View.OnClickListener() {
            @Override
            public void onClick(View view) { pick(PICK_GAME); }
        });
        game.addView(chooseGame, spaced(12));

        LinearLayout options = card(page, PortraitText.OPTIONS);
        readabletro = option(options, PortraitText.READABLETRO.get(), PortraitText.READABLETRO_INFO.get(), "readabletro", true);
        crt = option(options, PortraitText.CRT.get(), PortraitText.CRT_INFO.get(), "crt", true);
        String smods = "";
        try {
            smods = installer.steamodded();
        } catch (IOException e) {
            PortraitExternalStorage.warn("launcher", e);
        }
        // Not kept as "steamodded": the first versions left an off there that nobody had chosen.
        steamodded = option(options, PortraitText.STEAMODDED.get(smods).trim(), PortraitText.STEAMODDED_INFO.get(modsPath()), "smods", true);
        if (PortraitDiscord.isInside(getClassLoader())) options.addView(label(PortraitText.DISCORD.get(), 14, MUTED), spaced(12));

        LinearLayout save = card(page, PortraitText.SAVE);
        saveText = label(PortraitText.SAVE_INFO.get(), 16, TEXT);
        save.addView(saveText);
        chooseSave = button(PortraitText.CHOOSE_SAVE, CARD, new View.OnClickListener() {
            @Override
            public void onClick(View view) { pick(PICK_SAVE); }
        });
        save.addView(chooseSave, spaced(12));

        message = label("", 16, TEXT);
        message.setAccessibilityLiveRegion(View.ACCESSIBILITY_LIVE_REGION_POLITE);
        page.addView(message, spaced(20));
        progress = new ProgressBar(this, null, android.R.attr.progressBarStyleHorizontal);
        progress.setProgressTintList(ColorStateList.valueOf(BLUE));
        page.addView(progress, spaced(8));
        install = button(PortraitText.INSTALL, RED, new View.OnClickListener() {
            @Override
            public void onClick(View view) { install(false); }
        });
        page.addView(install, spaced(12));
        play = button(PortraitText.PLAY, BLUE, new View.OnClickListener() {
            @Override
            public void onClick(View view) { play(); }
        });
        page.addView(play, spaced(12));

        ScrollView scroll = new ScrollView(this);
        scroll.setBackgroundColor(BACKGROUND);
        scroll.setFillViewport(true);
        scroll.setFitsSystemWindows(true);
        scroll.addView(page);
        return scroll;
    }

    /** The mod folder as the player finds it in a file manager. */
    private String modsPath() {
        return PortraitExternalStorage.hasAccess() ? "Documents/Balatro/ASET/Mods" : "ASET/Mods";
    }

    private LinearLayout column() {
        LinearLayout column = new LinearLayout(this);
        column.setOrientation(LinearLayout.VERTICAL);
        return column;
    }

    private LinearLayout.LayoutParams spaced(int top) {
        LinearLayout.LayoutParams params = new LinearLayout.LayoutParams(
                ViewGroup.LayoutParams.MATCH_PARENT, ViewGroup.LayoutParams.WRAP_CONTENT);
        params.topMargin = dp(top);
        return params;
    }

    private TextView label(String text, int size, int color) {
        TextView label = new TextView(this);
        label.setText(text);
        label.setTextSize(size);
        label.setTextColor(color);
        return label;
    }

    private LinearLayout card(LinearLayout page, PortraitText heading) {
        LinearLayout card = column();
        GradientDrawable shape = new GradientDrawable();
        shape.setColor(CARD);
        shape.setCornerRadius(dp(14));
        card.setBackground(shape);
        card.setPadding(dp(16), dp(14), dp(16), dp(16));
        TextView title = label(heading.get(), 14, MUTED);
        title.setPadding(0, 0, 0, dp(6));
        card.addView(title);
        page.addView(card, spaced(16));
        return card;
    }

    private TextView button(PortraitText text, int color, View.OnClickListener action) {
        TextView button = label(text.get(), 17, Color.WHITE);
        button.setGravity(Gravity.CENTER);
        button.setMinHeight(dp(color == CARD ? 48 : 58));
        button.setTypeface(Typeface.DEFAULT_BOLD);
        GradientDrawable shape = new GradientDrawable();
        shape.setColor(color);
        shape.setCornerRadius(dp(12));
        if (color == CARD) shape.setStroke(dp(1.5f), LINE);
        button.setBackground(new RippleDrawable(ColorStateList.valueOf(Color.argb(60, 255, 255, 255)), shape, null));
        button.setFocusable(true);
        button.setOnClickListener(action);
        return button;
    }

    private Switch option(LinearLayout card, String name, String info, final String key, boolean fallback) {
        final Switch option = new Switch(this);
        option.setText(name);
        option.setTextSize(16);
        option.setTextColor(TEXT);
        option.setMinHeight(dp(48));
        option.setChecked(Boolean.parseBoolean(settings.getProperty(key, String.valueOf(fallback))));
        option.setOnCheckedChangeListener(new CompoundButton.OnCheckedChangeListener() {
            @Override
            public void onCheckedChanged(CompoundButton view, boolean on) { refresh(); }
        });
        card.addView(option, spaced(2));
        card.addView(label(info, 14, MUTED));
        return option;
    }

    private void show(String text) { message.setText(text); }

    /** Something else is chosen than what is installed. */
    private boolean changed() {
        return !chosen.id.equals(settings.getProperty("source"))
                || !(version + " " + chosen.stamp).equals(settings.getProperty("installed"))
                || !String.valueOf(readabletro.isChecked()).equals(settings.getProperty("readabletro"))
                || !String.valueOf(crt.isChecked()).equals(settings.getProperty("crt"))
                || !String.valueOf(steamodded.isChecked()).equals(settings.getProperty("smods"))
                || steamodded.isChecked() && noSteamodded;
    }

    private void refresh() {
        boolean installed = game(this).isFile();
        boolean ready = !busy;
        allow.setVisibility(ready && sources.isEmpty() && PortraitExternalStorage.isSupported()
                && !PortraitExternalStorage.hasAccess() ? View.VISIBLE : View.GONE);
        for (View view : new View[] {chooseGame, chooseSave, readabletro, crt, steamodded}) view.setEnabled(ready);
        chooseGame.setAlpha(ready ? 1 : 0.4f);
        chooseSave.setAlpha(ready ? 1 : 0.4f);
        message.setVisibility(message.getText().length() > 0 ? View.VISIBLE : View.GONE);
        progress.setVisibility(busy ? View.VISIBLE : View.GONE);
        install.setText((installed ? PortraitText.APPLY : PortraitText.INSTALL).get());
        install.setVisibility(ready && chosen != null && (!installed || changed()) ? View.VISIBLE : View.GONE);
        play.setVisibility(ready && installed ? View.VISIBLE : View.GONE);
        if (busy) getWindow().addFlags(WindowManager.LayoutParams.FLAG_KEEP_SCREEN_ON);
        else getWindow().clearFlags(WindowManager.LayoutParams.FLAG_KEEP_SCREEN_ON);
    }

    private void showSources() {
        gameText.setVisibility(sources.isEmpty() ? View.VISIBLE : View.GONE);
        gameText.setText((PortraitExternalStorage.isSupported() && !PortraitExternalStorage.hasAccess()
                ? PortraitText.NO_GAME_SEEN : PortraitText.NO_GAME).get());
        games.removeAllViews();
        for (final Source source : sources) {
            RadioButton row = new RadioButton(this);
            row.setText(source.label());
            row.setTextSize(16);
            row.setTextColor(TEXT);
            row.setButtonTintList(ColorStateList.valueOf(TEXT));
            row.setMinHeight(dp(48));
            row.setChecked(source == chosen);
            row.setOnClickListener(new View.OnClickListener() {
                @Override
                public void onClick(View view) {
                    if (!busy) chosen = source;
                    showSources();
                }
            });
            games.addView(row);
        }
        refresh();
    }

    // ── work, off the main thread ──

    private abstract class Work implements Runnable {
        private Exception error;

        abstract void run(PortraitInstaller.Progress progress) throws Exception;

        abstract void done(Exception error);

        void start() {
            busy = true;
            progress.setProgress(0);
            refresh();
            new Thread(this).start();
        }

        /** What the percentage is about, or null to leave the text alone. */
        PortraitText doing() { return null; }

        @Override
        public final void run() {
            if (Looper.myLooper() == Looper.getMainLooper()) {
                busy = false;
                if (isDestroyed()) return;
                done(error);
                if (!busy && waiting != null) {
                    Intent data = waiting;
                    waiting = null;
                    take(waitingFor, data);
                }
                return;
            }
            try {
                run(new PortraitInstaller.Progress() {
                    private int last = -1;

                    @Override
                    public void at(final int percent) {
                        if (percent == last) return;
                        last = percent;
                        handler.post(new Runnable() {
                            @Override
                            public void run() {
                                progress.setProgress(percent);
                                if (doing() != null) show(doing().get(String.valueOf(percent)));
                                refresh();
                            }
                        });
                    }
                });
            } catch (Exception e) {
                PortraitExternalStorage.warn("launcher", e);
                error = e;
            }
            handler.post(this);
        }
    }

    private void look(final boolean update) {
        new Work() {
            private List<Source> found = new ArrayList<Source>();

            @Override
            void run(PortraitInstaller.Progress progress) {
                noSteamodded = !PortraitInstaller.hasSteamodded(PortraitExternalStorage.modsFolder(PortraitLauncher.this));
                // An update goes on with the same copy and has no need to look for others.
                Source last = update ? last() : null;
                found = last != null && check(last) ? Collections.singletonList(last) : find();
            }

            @Override
            void done(Exception error) {
                String last = settings.getProperty("source", "");
                String keep = chosen != null ? chosen.id : last;
                sources = found;
                chosen = sources.isEmpty() ? null : sources.get(0);
                boolean same = false;
                for (Source source : sources) {
                    if (source.id.equals(keep)) {
                        chosen = source;
                        same = true;
                    }
                }
                if (update && !same) show(PortraitText.GAME_GONE.get());
                showSources();
                // The app or the game was updated: the same choices again, and on into the game.
                if (update && same) install(true);
            }
        }.start();
    }

    private Set<String> options() {
        Set<String> options = new HashSet<String>();
        if (readabletro.isChecked()) options.add("readabletro");
        if (!crt.isChecked()) options.add("nocrt");
        return options;
    }

    private void install(final boolean update) {
        final Source source = chosen;
        final boolean mods = steamodded.isChecked();
        final Set<String> options = options();
        new Work() {
            private boolean ownSteamodded;

            @Override
            PortraitText doing() { return update ? PortraitText.UPDATING : PortraitText.INSTALLING; }

            @Override
            void run(PortraitInstaller.Progress progress) throws Exception {
                PortraitInstaller.Game game = new PortraitInstaller.Game(source.file, inner());
                try {
                    installer.build(game, options, game(PortraitLauncher.this), progress);
                } finally {
                    game.close();
                }
                if (mods) {
                    ownSteamodded = !installer.installSteamodded(PortraitExternalStorage.modsFolder(PortraitLauncher.this),
                            new File(home(PortraitLauncher.this), "steamodded.zip"));
                }
                importSave();
                settings.setProperty("source", source.id);
                settings.setProperty("stamp", source.stamp);
                settings.setProperty("installed", installer.version() + " " + source.stamp);
                settings.setProperty("readabletro", String.valueOf(readabletro.isChecked()));
                settings.setProperty("crt", String.valueOf(crt.isChecked()));
                settings.setProperty("smods", String.valueOf(mods));
                settings.remove("refused");
                store();
            }

            @Override
            void done(Exception error) {
                if (error != null) {
                    failed(error, source);
                    refresh();
                    return;
                }
                if (ownSteamodded && !update) {
                    Toast.makeText(getApplicationContext(), PortraitText.OWN_STEAMODDED.get(), Toast.LENGTH_LONG).show();
                }
                open();
            }
        }.start();
    }

    private void failed(Exception error, Source source) {
        String version = error instanceof PortraitInstaller.NotUsable ? ((PortraitInstaller.NotUsable) error).version : null;
        String text = PortraitText.FAILED.get(error.getMessage());
        try {
            if (version != null && !installer.isTested(version)) {
                StringBuilder tested = new StringBuilder();
                for (String one : installer.lines("tested.txt")) tested.append(tested.length() > 0 ? ", " : "").append(one);
                text = PortraitText.OTHER_VERSION.get(version, tested);
            }
            // The game installed before still works; do not stop at this screen every time.
            if (game(this).isFile() && source.id.equals(settings.getProperty("source"))) {
                settings.setProperty("refused", installer.version() + " " + source.stamp);
                store();
            }
        } catch (IOException e) {
            PortraitExternalStorage.warn("launcher", e);
        }
        show(text);
    }

    private void importSave() throws IOException {
        if (!saveChosen) return;
        PortraitInstaller.importSaves(saveFile(), PortraitExternalStorage.savesFolder(this), PortraitExternalStorage.freshBackup(this));
        saveFile().delete();
        saveChosen = false;
    }

    private void play() {
        // A save chosen after the install.
        if (!saveChosen) {
            open();
            return;
        }
        new Work() {
            @Override
            void run(PortraitInstaller.Progress progress) throws Exception { importSave(); }

            @Override
            void done(Exception error) {
                if (error == null) {
                    open();
                    return;
                }
                show(PortraitText.FAILED.get(error.getMessage()));
                refresh();
            }
        }.start();
    }

    /** The game's process keeps what it was started with, and may still hold a game from before. */
    private void stopGame() {
        List<ActivityManager.RunningAppProcessInfo> running =
                ((ActivityManager) getSystemService(ACTIVITY_SERVICE)).getRunningAppProcesses();
        if (running == null) return;
        for (ActivityManager.RunningAppProcessInfo process : running) {
            if (!process.processName.equals(getPackageName())) continue;
            Process.killProcess(process.pid);
            File gone = new File("/proc/" + process.pid);
            for (int n = 0; n < 50 && gone.exists(); n++) SystemClock.sleep(20);
        }
    }

    /** Android lets no app open a screen from behind another; then the game opens when the player is back. */
    private void open() {
        openLater = !front;
        if (openLater) {
            refresh();
            return;
        }
        stopGame();
        startActivity(new Intent().setClassName(this, "org.love2d.android.GameActivity"));
        finish();
    }

    // ── choosing files ──

    private void pick(int what) {
        try {
            startActivityForResult(new Intent(Intent.ACTION_OPEN_DOCUMENT).addCategory(Intent.CATEGORY_OPENABLE)
                    .setType(what == PICK_SAVE ? "application/zip" : "*/*"), what);
        } catch (RuntimeException e) {
            show(PortraitText.FAILED.get(e.getMessage()));
            refresh();
        }
    }

    @Override
    protected void onActivityResult(int what, int result, Intent data) {
        if (result != RESULT_OK || data == null || data.getData() == null) return;
        if (busy) {
            waiting = data;
            waitingFor = what;
        } else {
            take(what, data);
        }
    }

    private void take(final int what, Intent data) {
        final Uri uri = data.getData();
        new Work() {
            private Source source;
            private String name = "Balatro";
            private String profiles = "";

            @Override
            PortraitText doing() { return PortraitText.COPYING; }

            @Override
            void run(PortraitInstaller.Progress progress) throws Exception {
                long size = 0;
                Cursor about = getContentResolver().query(uri, null, null, null, null);
                if (about != null) {
                    try {
                        if (about.moveToFirst()) {
                            int column = about.getColumnIndex(OpenableColumns.DISPLAY_NAME);
                            if (column >= 0 && about.getString(column) != null) name = about.getString(column);
                            column = about.getColumnIndex(OpenableColumns.SIZE);
                            if (column >= 0) size = about.getLong(column);
                        }
                    } finally {
                        about.close();
                    }
                }
                name = name.replaceAll("[/\\\\]", "_");
                InputStream in = new Counted(getContentResolver().openInputStream(uri), size, progress);
                if (what == PICK_SAVE) {
                    PortraitFiles.write(in, saveFile());
                    PortraitZip zip = new PortraitZip(saveFile());
                    try {
                        for (Map.Entry<String, String> save : PortraitInstaller.findSaves(zip).entrySet()) {
                            String slot = save.getKey().substring(0, 1);
                            if (save.getKey().endsWith("/profile.jkr")) profiles += (profiles.isEmpty() ? "" : ", ") + slot;
                        }
                    } finally {
                        zip.close();
                    }
                    return;
                }
                PortraitExternalStorage.deleteTree(pickedFolder());
                File file = new File(pickedFolder(), name);
                PortraitFiles.write(in, file);
                source = fromFile(file);
                if (!check(source)) {
                    file.delete();
                    throw new PortraitInstaller.NotUsable(source.error, null);
                }
            }

            @Override
            void done(Exception error) {
                if (what == PICK_SAVE) {
                    saveChosen = error == null && !profiles.isEmpty();
                    saveText.setText(saveChosen ? PortraitText.SAVE_CHOSEN.get(profiles) : PortraitText.NO_SAVE.get());
                    show("");
                    refresh();
                    return;
                }
                if (error != null) {
                    show(error instanceof PortraitInstaller.NotUsable ? PortraitText.NOT_BALATRO.get(name)
                            : PortraitText.FAILED.get(error.getMessage()));
                    look(false);
                    return;
                }
                show("");
                chosen = source;
                look(false);
            }
        }.start();
    }

    /** Reports how much of a stream has been read. */
    private static final class Counted extends InputStream {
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
