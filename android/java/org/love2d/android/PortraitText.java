package org.love2d.android;

import java.util.Locale;

/** What the gate and the launcher say, in English and Bulgarian. */
final class PortraitText {
    private static PortraitText t(String en, String bg) { return new PortraitText(en, bg); }

    // Saves and mods
    static final PortraitText STORAGE_TITLE = t("Where should your saves live?", "Къде да са записите ти?");
    static final PortraitText STORAGE_ASK = t(
            "With all files access they go to Documents/Balatro. You can open them with any file manager, "
                    + "and they stay when you uninstall the app.\n\nWithout it they stay inside the app and the game works the same.",
            "С достъп до всички файлове отиват в Documents/Balatro. Отваряш ги с всеки файлов мениджър "
                    + "и остават, ако махнеш приложението.\n\nБез него остават вътре в приложението, а играта работи по същия начин.");
    static final PortraitText STORAGE_FINDS = t("It also lets the launcher find your Steam copy by itself.",
            "С него launcher-ът намира сам и Steam копието ти.");
    static final PortraitText ALLOW = t("Allow access", "Разреши достъп");
    static final PortraitText PLAY_WITHOUT = t("Play without it", "Играй без него");
    static final PortraitText LOST_TITLE = t("Your saves are out of reach", "Записите ти не се виждат");
    static final PortraitText LOST = t(
            "They are in Documents/Balatro, and access to it was turned off.\n\n"
                    + "Without access the game starts with a separate, older save. The one in Documents stays untouched.",
            "Те са в Documents/Balatro, а достъпът дотам е изключен.\n\n"
                    + "Без достъп играта тръгва с отделен, по-стар запис. Този в Documents остава непокътнат.");
    static final PortraitText TWO_SAVES_TITLE = t("Which save do you want to keep?", "Кой запис да остане?");
    static final PortraitText TWO_SAVES = t(
            "In Documents: last played %1$s\nIn the app: last played %2$s\n\nThe other one goes to Documents/Balatro/backups.",
            "В Documents: последно игран на %1$s\nВ приложението: последно игран на %2$s\n\nДругият отива в Documents/Balatro/backups.");
    static final PortraitText KEEP_DOCUMENTS = t("Documents", "От Documents");
    static final PortraitText KEEP_PHONE = t("App", "От приложението");
    static final PortraitText MOVING = t("Moving saves and mods…", "Премествам записите и модовете…");
    static final PortraitText MOVE_FAILED = t("Saves were not moved: %1$s", "Записите не са преместени: %1$s");

    // Launcher
    static final PortraitText GAME = t("Your Balatro", "Твоето Balatro");
    static final PortraitText LOOKING = t("Looking for Balatro on this phone…", "Търся Balatro на телефона…");
    static final PortraitText NO_GAME = t(
            "Balatro was not found. Install it from Google Play, or copy Balatro.exe or Balatro.love from Steam to this phone.",
            "Не намерих Balatro. Инсталирай го от Google Play или копирай на телефона Balatro.exe или Balatro.love от Steam.");
    static final PortraitText NO_GAME_SEEN = t(
            "Balatro from Google Play was not found. Without access to your files Android does not show me a Steam copy. "
                    + "Allow it and I will find it myself, or choose the file.",
            "Не намерих Balatro от Google Play. Без достъп до файловете Android не ми показва копие от Steam. "
                    + "Разреши го и ще го намеря сам, или избери файла.");
    static final PortraitText FROM_PLAY = t("Google Play, version %1$s", "Google Play, версия %1$s");
    static final PortraitText FROM_FILE = t("%2$s, version %1$s", "%2$s, версия %1$s");
    static final PortraitText CHOOSE_GAME = t("Choose a Steam file", "Избери файл от Steam");
    static final PortraitText OPTIONS = t("Options", "Настройки");
    static final PortraitText READABLETRO = t("Readabletro font and textures", "Шрифт и текстури Readabletro");
    static final PortraitText READABLETRO_INFO = t("Sharper text and cards on a small screen", "По-четлив текст и карти на малък екран");
    static final PortraitText CRT = t("CRT effect", "CRT ефект");
    static final PortraitText CRT_INFO = t("The old-screen look. Off saves battery", "Вид на стар екран. Изключен пести батерия");
    static final PortraitText STEAMODDED = t("Steamodded %1$s", "Steamodded %1$s");
    static final PortraitText STEAMODDED_INFO = t("Needed for mods. They go in %1$s", "Нужен е за модове. Те стоят в %1$s");
    static final PortraitText DISCORD = t(
            "Discord status: you turn it on in the game, Options → Settings → Discord. For age 13 and up.",
            "Статус в Discord: включва се в играта, Options → Settings → Discord. От 13 години нагоре.");
    static final PortraitText SAVE = t("Your progress", "Твоят напредък");
    static final PortraitText SAVE_INFO = t(
            "Bring a save from Google Takeout or a zipped Steam save folder.",
            "Внеси запис от Google Takeout или архивирана (.zip) папка със записи от Steam.");
    static final PortraitText CHOOSE_SAVE = t("Choose a save", "Избери запис");
    static final PortraitText SAVE_CHOSEN = t("Ready to import: profile %1$s", "Готов за внасяне: профил %1$s");
    static final PortraitText NO_SAVE = t("No Balatro save in this file.", "В този файл няма запис от Balatro.");
    static final PortraitText INSTALL = t("Install", "Инсталирай");
    static final PortraitText APPLY = t("Apply and play", "Приложи и играй");
    static final PortraitText PLAY = t("Play", "Играй");
    static final PortraitText COPYING = t("Copying the file… %1$s%%", "Копирам файла… %1$s%%");
    static final PortraitText INSTALLING = t("Installing… %1$s%%", "Инсталирам… %1$s%%");
    static final PortraitText UPDATING = t("Updating… %1$s%%", "Обновявам… %1$s%%");
    static final PortraitText OWN_STEAMODDED = t("Your own Steamodded stays as it is.", "Твоят Steamodded остава както е.");
    static final PortraitText FAILED = t("That did not work: %1$s", "Не се получи: %1$s");
    static final PortraitText NOT_BALATRO = t("%1$s is not Balatro.", "%1$s не е Balatro.");
    static final PortraitText OTHER_VERSION = t(
            "This Balatro is version %1$s, and this app is made for %2$s. Look for an update of the app.",
            "Това Balatro е версия %1$s, а приложението е направено за %2$s. Потърси обновление на приложението.");
    static final PortraitText GAME_GONE = t(
            "The Balatro it was installed from is no longer on this phone. Choose one to update, or keep playing.",
            "Balatro, от което е инсталирана играта, вече не е на телефона. Избери друго, за да обновиш, или продължи да играеш.");

    private final String en;
    private final String bg;

    private PortraitText(String en, String bg) {
        this.en = en;
        this.bg = bg;
    }

    String get(Object... values) {
        String text = Locale.getDefault().getLanguage().equals("bg") ? bg : en;
        return values.length == 0 ? text : String.format(text, values);
    }
}
