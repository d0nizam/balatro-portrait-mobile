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
import android.provider.OpenableColumns;
import android.view.Gravity;
import android.view.View;
import android.view.ViewGroup;
import android.view.WindowManager;
import android.widget.LinearLayout;
import android.widget.ProgressBar;
import android.widget.RadioButton;
import android.widget.ScrollView;
import android.widget.Switch;
import android.widget.TextView;

import dalvik.system.DexClassLoader;

import java.io.File;
import java.io.FileInputStream;
import java.io.FileOutputStream;
import java.io.IOException;
import java.io.InputStream;
import java.io.OutputStream;
import java.lang.reflect.InvocationTargetException;
import java.util.ArrayList;
import java.util.Collections;
import java.util.HashSet;
import java.util.List;
import java.util.Map;
import java.util.Properties;
import java.util.Set;

/**
 * The launcher: finds the player's Balatro on the phone, installs the portrait game from it
 * and opens it. It shows up the first time, after an update of the app or of the game, and
 * when something is wrong; otherwise the app icon goes straight into the game. Holding the
 * icon offers it any other time.
 *
 * It has a process of its own, and the game's starts after it: a Steamodded or a Discord put
 * in place here is on from the next start, also when the game was open.
 */
public class PortraitLauncher extends Activity {
    /** Balatro from Google Play, and Lovely Mobile Maker's app with the Steam game in it. */
    private static final String[] PACKAGES = {"com.playstack.balatro.android", "systems.shorty.lmm"};
    private static final int PICK_GAME = 1;
    private static final int PICK_SAVE = 2;
    private static final int PICK_DISCORD = 3;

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
    private boolean saveChosen;
    private boolean busy;
    private boolean discordInside;
    /** Discord's file in Downloads, and whether the player went to get it: then it goes in without another tap. */
    private File discordFound;
    private boolean discordAwaited;
    /** A file chosen while something else was running, as when Android rebuilt this screen meanwhile. */
    private Intent waiting;
    private int waitingFor;

    private LinearLayout games;
    private Switch readabletro;
    private Switch crt;
    private Switch steamodded;
    private TextView gameText;
    private TextView saveText;
    private TextView discordText;
    private TextView message;
    private TextView chooseGame;
    private TextView chooseSave;
    private TextView discordSteps;
    private TextView openDiscord;
    private TextView enableDiscord;
    private TextView chooseDiscord;
    private TextView removeDiscord;
    private TextView install;
    private TextView play;
    private ProgressBar progress;

    // ── what is installed ──

    /** Its own folder beside the save folder, never shared and never in a backup. */
    private static File home(Context context) {
        return new File(PortraitExternalStorage.saveRoot(context), "portrait_launcher");
    }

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
        return settings;
    }

    private void store() throws IOException {
        PortraitExternalStorage.mkdirs(home(this));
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

    private List<Source> find() {
        List<Source> found = new ArrayList<Source>();
        for (String name : PACKAGES) {
            Source source = fromPackage(this, name);
            if (source != null) found.add(source);
        }
        File picked = picked();
        if (picked != null) found.add(fromFile(picked));
        File shared = Environment.getExternalStorageDirectory();
        for (String folder : new String[] {"Download", "Documents", "Documents/Balatro"}) {
            File[] files = new File(shared, folder).listFiles();
            if (files == null) continue;
            for (File file : files) {
                String name = file.getName().toLowerCase(java.util.Locale.ROOT);
                if (name.equals("balatro.exe") || name.equals("balatro.love")) found.add(fromFile(file));
            }
        }
        List<Source> usable = new ArrayList<Source>();
        for (Source source : found) if (check(source)) usable.add(source);
        return usable;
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
        saveFile().delete();
        discordInside = PortraitDiscord.isInside(getClassLoader(), getFilesDir());
        setContentView(screen());
        look(game(this).isFile() && !getIntent().getBooleanExtra(PortraitStorageGate.LAUNCHER, false));
        offer();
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

        TextView title = label("Balatro Portrait", 28, TEXT);
        title.setTypeface(Typeface.DEFAULT_BOLD);
        page.addView(title);
        String version = "";
        try {
            version = installer.lines("version.txt").get(1);
        } catch (IOException e) {
            PortraitExternalStorage.warn("launcher", e);
        }
        page.addView(label(version, 14, MUTED));

        LinearLayout game = card(page, PortraitText.GAME);
        gameText = label(PortraitText.LOOKING.get(), 16, TEXT);
        game.addView(gameText);
        games = column();
        game.addView(games);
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
        steamodded = option(options, PortraitText.STEAMODDED.get(smods).trim(), PortraitText.STEAMODDED_INFO.get(modsPath()), "steamodded", false);

        LinearLayout discord = card(page, PortraitText.DISCORD);
        discordText = label("", 16, TEXT);
        discord.addView(discordText);
        discordSteps = label(PortraitText.DISCORD_STEPS.get((PortraitExternalStorage.hasAccess()
                ? PortraitText.DISCORD_COMES : PortraitText.DISCORD_PICK).get()), 14, MUTED);
        discord.addView(discordSteps, spaced(8));
        openDiscord = button(PortraitText.OPEN_DISCORD, CARD, new View.OnClickListener() {
            @Override
            public void onClick(View view) { openDiscord(); }
        });
        discord.addView(openDiscord, spaced(12));
        enableDiscord = button(PortraitText.ENABLE_DISCORD, BLUE, new View.OnClickListener() {
            @Override
            public void onClick(View view) { take(PICK_DISCORD, new Intent().setData(Uri.fromFile(discordFound))); }
        });
        discord.addView(enableDiscord, spaced(12));
        chooseDiscord = button(PortraitText.CHOOSE_DISCORD, CARD, new View.OnClickListener() {
            @Override
            public void onClick(View view) { pick(PICK_DISCORD); }
        });
        discord.addView(chooseDiscord, spaced(8));
        removeDiscord = button(PortraitText.REMOVE_DISCORD, CARD, new View.OnClickListener() {
            @Override
            public void onClick(View view) { removeDiscord(); }
        });
        discord.addView(removeDiscord, spaced(8));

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
        card.addView(option, spaced(2));
        card.addView(label(info, 14, MUTED));
        return option;
    }

    private void show(String text) { message.setText(text); }

    private void refresh() {
        boolean installed = game(this).isFile();
        boolean ready = !busy;
        for (View view : new View[] {readabletro, crt, steamodded}) view.setEnabled(ready);
        for (View view : new View[] {chooseGame, chooseSave, openDiscord, enableDiscord, chooseDiscord, removeDiscord}) {
            view.setEnabled(ready);
            view.setAlpha(ready ? 1 : 0.4f);
        }
        boolean discord = PortraitDiscord.isInstalled(getFilesDir());
        boolean possible = !discordInside && Build.VERSION.SDK_INT >= 29;
        boolean missing = possible && !discord;
        discordText.setText(discordInside || discord ? PortraitText.DISCORD_READY.get() : !possible ? PortraitText.DISCORD_OLD.get()
                : PortraitText.DISCORD_INFO.get() + (discordFound == null ? "" : "\n" + PortraitText.DISCORD_FOUND.get(discordFound.getName())));
        discordSteps.setVisibility(missing && discordFound == null ? View.VISIBLE : View.GONE);
        openDiscord.setVisibility(missing ? View.VISIBLE : View.GONE);
        enableDiscord.setVisibility(missing && discordFound != null ? View.VISIBLE : View.GONE);
        chooseDiscord.setVisibility(missing ? View.VISIBLE : View.GONE);
        removeDiscord.setVisibility(possible && discord ? View.VISIBLE : View.GONE);
        message.setVisibility(message.getText().length() > 0 ? View.VISIBLE : View.GONE);
        progress.setVisibility(busy ? View.VISIBLE : View.GONE);
        install.setVisibility(ready && chosen != null ? View.VISIBLE : View.GONE);
        play.setVisibility(ready && installed ? View.VISIBLE : View.GONE);
        if (busy) getWindow().addFlags(WindowManager.LayoutParams.FLAG_KEEP_SCREEN_ON);
        else getWindow().clearFlags(WindowManager.LayoutParams.FLAG_KEEP_SCREEN_ON);
    }

    private void showSources() {
        gameText.setVisibility(sources.isEmpty() ? View.VISIBLE : View.GONE);
        gameText.setText(PortraitText.NO_GAME.get());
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
            void run(PortraitInstaller.Progress progress) { found = find(); }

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
                settings.setProperty("steamodded", String.valueOf(mods));
                settings.remove("refused");
                store();
            }

            @Override
            void done(Exception error) {
                if (error == null && update) {
                    open();
                    return;
                }
                if (error == null) show((ownSteamodded ? PortraitText.OWN_STEAMODDED : PortraitText.DONE).get());
                else failed(error, source);
                refresh();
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
        File backups = PortraitExternalStorage.hasAccess() ? PortraitExternalStorage.freshBackup()
                : PortraitExternalStorage.backupIn(new File(PortraitExternalStorage.saveRoot(this), "backups"));
        PortraitInstaller.importSaves(saveFile(), PortraitExternalStorage.savesFolder(this), backups);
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

    private void openDiscord() {
        try {
            startActivity(new Intent(Intent.ACTION_VIEW, Uri.parse(PortraitDiscord.PORTAL)));
            discordAwaited = true;
        } catch (RuntimeException e) {
            show(PortraitText.FAILED.get(e.getMessage()));
            refresh();
        }
    }

    /** While this screen is open: is Discord's file in Downloads by now? */
    private final Runnable lookForDiscord = new Runnable() {
        @Override
        public void run() {
            File found = PortraitDiscord.find(Environment.getExternalStoragePublicDirectory(Environment.DIRECTORY_DOWNLOADS));
            if (!busy) {
                boolean news = found == null ? discordFound != null : !found.equals(discordFound);
                discordFound = found;
                if (news) refresh();
                if (news && found != null && discordAwaited) {
                    discordAwaited = false;
                    enableDiscord.performClick();
                }
            }
            handler.postDelayed(this, 2000);
        }
    };

    @Override
    protected void onResume() {
        super.onResume();
        handler.post(lookForDiscord);
    }

    @Override
    protected void onPause() {
        super.onPause();
        handler.removeCallbacks(lookForDiscord);
    }

    private void discord(File file, PortraitInstaller.Progress progress) throws Exception {
        PortraitDiscord.install(file, getFilesDir(), Process.is64Bit() ? "arm64-v8a" : "armeabi-v7a", new PortraitDiscord.Dexer() {
            @Override
            public void run(File[] jars, File out) throws Exception { dex(jars, out); }
        }, progress);
    }

    /** Google's D8 is in the APK as data, for the one time that Discord is added. */
    private void dex(File[] jars, File out) throws Exception {
        File d8 = new File(home(this), "dexer.jar");
        try {
            PortraitFiles.write(getAssets().open("portrait/dexer.jar"), d8);
            if (!d8.setReadOnly()) throw new IOException("cannot protect " + d8);
            // Not under the app's own classes: both have short names of the same kind.
            new DexClassLoader(d8.getPath(), null, null, getClassLoader().getParent()).loadClass("org.love2d.android.PortraitDexer")
                    .getMethod("run", File[].class, File.class, int.class).invoke(null, jars, out, 29);
        } catch (InvocationTargetException e) {
            throw new IOException(String.valueOf(e.getCause()), e);
        } finally {
            d8.delete();
        }
    }

    private void removeDiscord() {
        try {
            PortraitDiscord.remove(getFilesDir());
            show("");
        } catch (IOException e) {
            show(PortraitText.FAILED.get(e.getMessage()));
        }
        refresh();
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

    private void open() {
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
            PortraitText doing() { return what == PICK_DISCORD ? PortraitText.DISCORD_COPYING : PortraitText.COPYING; }

            @Override
            void run(PortraitInstaller.Progress progress) throws Exception {
                if ("file".equals(uri.getScheme())) {
                    discord(new File(uri.getPath()), progress);
                    return;
                }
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
                InputStream in = new PortraitFiles.Counted(getContentResolver().openInputStream(uri), size, progress);
                if (what == PICK_DISCORD) {
                    File file = new File(home(PortraitLauncher.this), "discord.chosen");
                    try {
                        PortraitFiles.write(in, file);
                        discord(file, progress);
                    } finally {
                        file.delete();
                    }
                    return;
                }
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
                if (what == PICK_DISCORD) {
                    show(error == null ? "" : error instanceof PortraitDiscord.Refused ? error.getMessage()
                            : PortraitText.FAILED.get(error.getMessage()));
                    refresh();
                    return;
                }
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
}
