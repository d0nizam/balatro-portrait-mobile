.class final Lorg/love2d/android/PortraitText;
.super Ljava/lang/Object;

# static fields
.field static final ALLOW:Lorg/love2d/android/PortraitText;

.field static final CHOOSE_DISCORD:Lorg/love2d/android/PortraitText;

.field static final CHOOSE_GAME:Lorg/love2d/android/PortraitText;

.field static final CHOOSE_SAVE:Lorg/love2d/android/PortraitText;

.field static final COPYING:Lorg/love2d/android/PortraitText;

.field static final CRT:Lorg/love2d/android/PortraitText;

.field static final CRT_INFO:Lorg/love2d/android/PortraitText;

.field static final DISCORD:Lorg/love2d/android/PortraitText;

.field static final DISCORD_COMES:Lorg/love2d/android/PortraitText;

.field static final DISCORD_COPYING:Lorg/love2d/android/PortraitText;

.field static final DISCORD_FOUND:Lorg/love2d/android/PortraitText;

.field static final DISCORD_INFO:Lorg/love2d/android/PortraitText;

.field static final DISCORD_NOT_IT:Lorg/love2d/android/PortraitText;

.field static final DISCORD_NO_ACCESS:Lorg/love2d/android/PortraitText;

.field static final DISCORD_OLD:Lorg/love2d/android/PortraitText;

.field static final DISCORD_OTHER_SDK:Lorg/love2d/android/PortraitText;

.field static final DISCORD_PICK:Lorg/love2d/android/PortraitText;

.field static final DISCORD_READY:Lorg/love2d/android/PortraitText;

.field static final DISCORD_STEPS:Lorg/love2d/android/PortraitText;

.field static final DONE:Lorg/love2d/android/PortraitText;

.field static final ENABLE_DISCORD:Lorg/love2d/android/PortraitText;

.field static final FAILED:Lorg/love2d/android/PortraitText;

.field static final FROM_FILE:Lorg/love2d/android/PortraitText;

.field static final FROM_PLAY:Lorg/love2d/android/PortraitText;

.field static final GAME:Lorg/love2d/android/PortraitText;

.field static final GAME_GONE:Lorg/love2d/android/PortraitText;

.field static final INSTALL:Lorg/love2d/android/PortraitText;

.field static final INSTALLING:Lorg/love2d/android/PortraitText;

.field static final KEEP_DOCUMENTS:Lorg/love2d/android/PortraitText;

.field static final KEEP_PHONE:Lorg/love2d/android/PortraitText;

.field static final LOOKING:Lorg/love2d/android/PortraitText;

.field static final LOST:Lorg/love2d/android/PortraitText;

.field static final LOST_TITLE:Lorg/love2d/android/PortraitText;

.field static final MOVE_FAILED:Lorg/love2d/android/PortraitText;

.field static final MOVING:Lorg/love2d/android/PortraitText;

.field static final NOT_BALATRO:Lorg/love2d/android/PortraitText;

.field static final NO_GAME:Lorg/love2d/android/PortraitText;

.field static final NO_SAVE:Lorg/love2d/android/PortraitText;

.field static final OPEN_DISCORD:Lorg/love2d/android/PortraitText;

.field static final OPTIONS:Lorg/love2d/android/PortraitText;

.field static final OTHER_VERSION:Lorg/love2d/android/PortraitText;

.field static final OWN_STEAMODDED:Lorg/love2d/android/PortraitText;

.field static final PLAY:Lorg/love2d/android/PortraitText;

.field static final PLAY_WITHOUT:Lorg/love2d/android/PortraitText;

.field static final READABLETRO:Lorg/love2d/android/PortraitText;

.field static final READABLETRO_INFO:Lorg/love2d/android/PortraitText;

.field static final REMOVE_DISCORD:Lorg/love2d/android/PortraitText;

.field static final SAVE:Lorg/love2d/android/PortraitText;

.field static final SAVE_CHOSEN:Lorg/love2d/android/PortraitText;

.field static final SAVE_INFO:Lorg/love2d/android/PortraitText;

.field static final STEAMODDED:Lorg/love2d/android/PortraitText;

.field static final STEAMODDED_INFO:Lorg/love2d/android/PortraitText;

.field static final STORAGE_ASK:Lorg/love2d/android/PortraitText;

.field static final STORAGE_TITLE:Lorg/love2d/android/PortraitText;

.field static final TWO_SAVES:Lorg/love2d/android/PortraitText;

.field static final TWO_SAVES_TITLE:Lorg/love2d/android/PortraitText;

.field static final UPDATING:Lorg/love2d/android/PortraitText;

# instance fields
.field private final bg:Ljava/lang/String;

.field private final en:Ljava/lang/String;

# direct methods
.method static constructor <clinit>()V
    .locals 2

    const-string v0, "Where should your saves live?"

    const-string v1, "\u041a\u044a\u0434\u0435 \u0434\u0430 \u0441\u0430 \u0437\u0430\u043f\u0438\u0441\u0438\u0442\u0435 \u0442\u0438?"

    invoke-static {v0, v1}, Lorg/love2d/android/PortraitText;->t(Ljava/lang/String;Ljava/lang/String;)Lorg/love2d/android/PortraitText;

    move-result-object v0

    sput-object v0, Lorg/love2d/android/PortraitText;->STORAGE_TITLE:Lorg/love2d/android/PortraitText;

    const-string v0, "With all files access they go to Documents/Balatro. You can open them with any file manager, and they stay when you uninstall the app.\n\nWithout it they stay inside the app and the game works the same."

    const-string v1, "\u0421 \u0434\u043e\u0441\u0442\u044a\u043f \u0434\u043e \u0432\u0441\u0438\u0447\u043a\u0438 \u0444\u0430\u0439\u043b\u043e\u0432\u0435 \u043e\u0442\u0438\u0432\u0430\u0442 \u0432 Documents/Balatro. \u041e\u0442\u0432\u0430\u0440\u044f\u0448 \u0433\u0438 \u0441 \u0432\u0441\u0435\u043a\u0438 \u0444\u0430\u0439\u043b\u043e\u0432 \u043c\u0435\u043d\u0438\u0434\u0436\u044a\u0440 \u0438 \u043e\u0441\u0442\u0430\u0432\u0430\u0442, \u0430\u043a\u043e \u043c\u0430\u0445\u043d\u0435\u0448 \u043f\u0440\u0438\u043b\u043e\u0436\u0435\u043d\u0438\u0435\u0442\u043e.\n\n\u0411\u0435\u0437 \u043d\u0435\u0433\u043e \u043e\u0441\u0442\u0430\u0432\u0430\u0442 \u0432\u044a\u0442\u0440\u0435 \u0432 \u043f\u0440\u0438\u043b\u043e\u0436\u0435\u043d\u0438\u0435\u0442\u043e, \u0430 \u0438\u0433\u0440\u0430\u0442\u0430 \u0440\u0430\u0431\u043e\u0442\u0438 \u043f\u043e \u0441\u044a\u0449\u0438\u044f \u043d\u0430\u0447\u0438\u043d."

    invoke-static {v0, v1}, Lorg/love2d/android/PortraitText;->t(Ljava/lang/String;Ljava/lang/String;)Lorg/love2d/android/PortraitText;

    move-result-object v0

    sput-object v0, Lorg/love2d/android/PortraitText;->STORAGE_ASK:Lorg/love2d/android/PortraitText;

    const-string v0, "Allow access"

    const-string v1, "\u0420\u0430\u0437\u0440\u0435\u0448\u0438 \u0434\u043e\u0441\u0442\u044a\u043f"

    invoke-static {v0, v1}, Lorg/love2d/android/PortraitText;->t(Ljava/lang/String;Ljava/lang/String;)Lorg/love2d/android/PortraitText;

    move-result-object v0

    sput-object v0, Lorg/love2d/android/PortraitText;->ALLOW:Lorg/love2d/android/PortraitText;

    const-string v0, "Play without it"

    const-string v1, "\u0418\u0433\u0440\u0430\u0439 \u0431\u0435\u0437 \u043d\u0435\u0433\u043e"

    invoke-static {v0, v1}, Lorg/love2d/android/PortraitText;->t(Ljava/lang/String;Ljava/lang/String;)Lorg/love2d/android/PortraitText;

    move-result-object v0

    sput-object v0, Lorg/love2d/android/PortraitText;->PLAY_WITHOUT:Lorg/love2d/android/PortraitText;

    const-string v0, "Your saves are out of reach"

    const-string v1, "\u0417\u0430\u043f\u0438\u0441\u0438\u0442\u0435 \u0442\u0438 \u043d\u0435 \u0441\u0435 \u0432\u0438\u0436\u0434\u0430\u0442"

    invoke-static {v0, v1}, Lorg/love2d/android/PortraitText;->t(Ljava/lang/String;Ljava/lang/String;)Lorg/love2d/android/PortraitText;

    move-result-object v0

    sput-object v0, Lorg/love2d/android/PortraitText;->LOST_TITLE:Lorg/love2d/android/PortraitText;

    const-string v0, "They are in Documents/Balatro, and access to it was turned off.\n\nWithout access the game starts with a separate, older save. The one in Documents stays untouched."

    const-string v1, "\u0422\u0435 \u0441\u0430 \u0432 Documents/Balatro, \u0430 \u0434\u043e\u0441\u0442\u044a\u043f\u044a\u0442 \u0434\u043e\u0442\u0430\u043c \u0435 \u0438\u0437\u043a\u043b\u044e\u0447\u0435\u043d.\n\n\u0411\u0435\u0437 \u0434\u043e\u0441\u0442\u044a\u043f \u0438\u0433\u0440\u0430\u0442\u0430 \u0442\u0440\u044a\u0433\u0432\u0430 \u0441 \u043e\u0442\u0434\u0435\u043b\u0435\u043d, \u043f\u043e-\u0441\u0442\u0430\u0440 \u0437\u0430\u043f\u0438\u0441. \u0422\u043e\u0437\u0438 \u0432 Documents \u043e\u0441\u0442\u0430\u0432\u0430 \u043d\u0435\u043f\u043e\u043a\u044a\u0442\u043d\u0430\u0442."

    invoke-static {v0, v1}, Lorg/love2d/android/PortraitText;->t(Ljava/lang/String;Ljava/lang/String;)Lorg/love2d/android/PortraitText;

    move-result-object v0

    sput-object v0, Lorg/love2d/android/PortraitText;->LOST:Lorg/love2d/android/PortraitText;

    const-string v0, "Which save do you want to keep?"

    const-string v1, "\u041a\u043e\u0439 \u0437\u0430\u043f\u0438\u0441 \u0434\u0430 \u043e\u0441\u0442\u0430\u043d\u0435?"

    invoke-static {v0, v1}, Lorg/love2d/android/PortraitText;->t(Ljava/lang/String;Ljava/lang/String;)Lorg/love2d/android/PortraitText;

    move-result-object v0

    sput-object v0, Lorg/love2d/android/PortraitText;->TWO_SAVES_TITLE:Lorg/love2d/android/PortraitText;

    const-string v0, "In Documents: last played %1$s\nIn the app: last played %2$s\n\nThe other one goes to Documents/Balatro/backups."

    const-string v1, "\u0412 Documents: \u043f\u043e\u0441\u043b\u0435\u0434\u043d\u043e \u0438\u0433\u0440\u0430\u043d \u043d\u0430 %1$s\n\u0412 \u043f\u0440\u0438\u043b\u043e\u0436\u0435\u043d\u0438\u0435\u0442\u043e: \u043f\u043e\u0441\u043b\u0435\u0434\u043d\u043e \u0438\u0433\u0440\u0430\u043d \u043d\u0430 %2$s\n\n\u0414\u0440\u0443\u0433\u0438\u044f\u0442 \u043e\u0442\u0438\u0432\u0430 \u0432 Documents/Balatro/backups."

    invoke-static {v0, v1}, Lorg/love2d/android/PortraitText;->t(Ljava/lang/String;Ljava/lang/String;)Lorg/love2d/android/PortraitText;

    move-result-object v0

    sput-object v0, Lorg/love2d/android/PortraitText;->TWO_SAVES:Lorg/love2d/android/PortraitText;

    const-string v0, "Documents"

    const-string v1, "\u041e\u0442 Documents"

    invoke-static {v0, v1}, Lorg/love2d/android/PortraitText;->t(Ljava/lang/String;Ljava/lang/String;)Lorg/love2d/android/PortraitText;

    move-result-object v0

    sput-object v0, Lorg/love2d/android/PortraitText;->KEEP_DOCUMENTS:Lorg/love2d/android/PortraitText;

    const-string v0, "App"

    const-string v1, "\u041e\u0442 \u043f\u0440\u0438\u043b\u043e\u0436\u0435\u043d\u0438\u0435\u0442\u043e"

    invoke-static {v0, v1}, Lorg/love2d/android/PortraitText;->t(Ljava/lang/String;Ljava/lang/String;)Lorg/love2d/android/PortraitText;

    move-result-object v0

    sput-object v0, Lorg/love2d/android/PortraitText;->KEEP_PHONE:Lorg/love2d/android/PortraitText;

    const-string v0, "Moving saves and mods\u2026"

    const-string v1, "\u041f\u0440\u0435\u043c\u0435\u0441\u0442\u0432\u0430\u043c \u0437\u0430\u043f\u0438\u0441\u0438\u0442\u0435 \u0438 \u043c\u043e\u0434\u043e\u0432\u0435\u0442\u0435\u2026"

    invoke-static {v0, v1}, Lorg/love2d/android/PortraitText;->t(Ljava/lang/String;Ljava/lang/String;)Lorg/love2d/android/PortraitText;

    move-result-object v0

    sput-object v0, Lorg/love2d/android/PortraitText;->MOVING:Lorg/love2d/android/PortraitText;

    const-string v0, "Saves were not moved: %1$s"

    const-string v1, "\u0417\u0430\u043f\u0438\u0441\u0438\u0442\u0435 \u043d\u0435 \u0441\u0430 \u043f\u0440\u0435\u043c\u0435\u0441\u0442\u0435\u043d\u0438: %1$s"

    invoke-static {v0, v1}, Lorg/love2d/android/PortraitText;->t(Ljava/lang/String;Ljava/lang/String;)Lorg/love2d/android/PortraitText;

    move-result-object v0

    sput-object v0, Lorg/love2d/android/PortraitText;->MOVE_FAILED:Lorg/love2d/android/PortraitText;

    const-string v0, "Your Balatro"

    const-string v1, "\u0422\u0432\u043e\u0435\u0442\u043e Balatro"

    invoke-static {v0, v1}, Lorg/love2d/android/PortraitText;->t(Ljava/lang/String;Ljava/lang/String;)Lorg/love2d/android/PortraitText;

    move-result-object v0

    sput-object v0, Lorg/love2d/android/PortraitText;->GAME:Lorg/love2d/android/PortraitText;

    const-string v0, "Looking for Balatro on this phone\u2026"

    const-string v1, "\u0422\u044a\u0440\u0441\u044f Balatro \u043d\u0430 \u0442\u0435\u043b\u0435\u0444\u043e\u043d\u0430\u2026"

    invoke-static {v0, v1}, Lorg/love2d/android/PortraitText;->t(Ljava/lang/String;Ljava/lang/String;)Lorg/love2d/android/PortraitText;

    move-result-object v0

    sput-object v0, Lorg/love2d/android/PortraitText;->LOOKING:Lorg/love2d/android/PortraitText;

    const-string v0, "Balatro was not found. Install it from Google Play, or choose Balatro.exe or Balatro.love from your Steam copy."

    const-string v1, "\u041d\u0435 \u043d\u0430\u043c\u0435\u0440\u0438\u0445 Balatro. \u0418\u043d\u0441\u0442\u0430\u043b\u0438\u0440\u0430\u0439 \u0433\u043e \u043e\u0442 Google Play \u0438\u043b\u0438 \u0438\u0437\u0431\u0435\u0440\u0438 Balatro.exe \u0438\u043b\u0438 Balatro.love \u043e\u0442 Steam \u043a\u043e\u043f\u0438\u0435\u0442\u043e \u0441\u0438."

    invoke-static {v0, v1}, Lorg/love2d/android/PortraitText;->t(Ljava/lang/String;Ljava/lang/String;)Lorg/love2d/android/PortraitText;

    move-result-object v0

    sput-object v0, Lorg/love2d/android/PortraitText;->NO_GAME:Lorg/love2d/android/PortraitText;

    const-string v0, "Google Play, version %1$s"

    const-string v1, "Google Play, \u0432\u0435\u0440\u0441\u0438\u044f %1$s"

    invoke-static {v0, v1}, Lorg/love2d/android/PortraitText;->t(Ljava/lang/String;Ljava/lang/String;)Lorg/love2d/android/PortraitText;

    move-result-object v0

    sput-object v0, Lorg/love2d/android/PortraitText;->FROM_PLAY:Lorg/love2d/android/PortraitText;

    const-string v0, "%2$s, version %1$s"

    const-string v1, "%2$s, \u0432\u0435\u0440\u0441\u0438\u044f %1$s"

    invoke-static {v0, v1}, Lorg/love2d/android/PortraitText;->t(Ljava/lang/String;Ljava/lang/String;)Lorg/love2d/android/PortraitText;

    move-result-object v0

    sput-object v0, Lorg/love2d/android/PortraitText;->FROM_FILE:Lorg/love2d/android/PortraitText;

    const-string v0, "Choose a Steam file"

    const-string v1, "\u0418\u0437\u0431\u0435\u0440\u0438 \u0444\u0430\u0439\u043b \u043e\u0442 Steam"

    invoke-static {v0, v1}, Lorg/love2d/android/PortraitText;->t(Ljava/lang/String;Ljava/lang/String;)Lorg/love2d/android/PortraitText;

    move-result-object v0

    sput-object v0, Lorg/love2d/android/PortraitText;->CHOOSE_GAME:Lorg/love2d/android/PortraitText;

    const-string v0, "Options"

    const-string v1, "\u041d\u0430\u0441\u0442\u0440\u043e\u0439\u043a\u0438"

    invoke-static {v0, v1}, Lorg/love2d/android/PortraitText;->t(Ljava/lang/String;Ljava/lang/String;)Lorg/love2d/android/PortraitText;

    move-result-object v0

    sput-object v0, Lorg/love2d/android/PortraitText;->OPTIONS:Lorg/love2d/android/PortraitText;

    const-string v0, "Readabletro font and textures"

    const-string v1, "\u0428\u0440\u0438\u0444\u0442 \u0438 \u0442\u0435\u043a\u0441\u0442\u0443\u0440\u0438 Readabletro"

    invoke-static {v0, v1}, Lorg/love2d/android/PortraitText;->t(Ljava/lang/String;Ljava/lang/String;)Lorg/love2d/android/PortraitText;

    move-result-object v0

    sput-object v0, Lorg/love2d/android/PortraitText;->READABLETRO:Lorg/love2d/android/PortraitText;

    const-string v0, "Sharper text and cards on a small screen"

    const-string v1, "\u041f\u043e-\u0447\u0435\u0442\u043b\u0438\u0432 \u0442\u0435\u043a\u0441\u0442 \u0438 \u043a\u0430\u0440\u0442\u0438 \u043d\u0430 \u043c\u0430\u043b\u044a\u043a \u0435\u043a\u0440\u0430\u043d"

    invoke-static {v0, v1}, Lorg/love2d/android/PortraitText;->t(Ljava/lang/String;Ljava/lang/String;)Lorg/love2d/android/PortraitText;

    move-result-object v0

    sput-object v0, Lorg/love2d/android/PortraitText;->READABLETRO_INFO:Lorg/love2d/android/PortraitText;

    const-string v0, "CRT effect"

    const-string v1, "CRT \u0435\u0444\u0435\u043a\u0442"

    invoke-static {v0, v1}, Lorg/love2d/android/PortraitText;->t(Ljava/lang/String;Ljava/lang/String;)Lorg/love2d/android/PortraitText;

    move-result-object v0

    sput-object v0, Lorg/love2d/android/PortraitText;->CRT:Lorg/love2d/android/PortraitText;

    const-string v0, "The old-screen look. Off saves battery"

    const-string v1, "\u0412\u0438\u0434 \u043d\u0430 \u0441\u0442\u0430\u0440 \u0435\u043a\u0440\u0430\u043d. \u0418\u0437\u043a\u043b\u044e\u0447\u0435\u043d \u043f\u0435\u0441\u0442\u0438 \u0431\u0430\u0442\u0435\u0440\u0438\u044f"

    invoke-static {v0, v1}, Lorg/love2d/android/PortraitText;->t(Ljava/lang/String;Ljava/lang/String;)Lorg/love2d/android/PortraitText;

    move-result-object v0

    sput-object v0, Lorg/love2d/android/PortraitText;->CRT_INFO:Lorg/love2d/android/PortraitText;

    const-string v0, "Steamodded %1$s"

    invoke-static {v0, v0}, Lorg/love2d/android/PortraitText;->t(Ljava/lang/String;Ljava/lang/String;)Lorg/love2d/android/PortraitText;

    move-result-object v0

    sput-object v0, Lorg/love2d/android/PortraitText;->STEAMODDED:Lorg/love2d/android/PortraitText;

    const-string v0, "Needed for mods. They go in %1$s"

    const-string v1, "\u041d\u0443\u0436\u0435\u043d \u0435 \u0437\u0430 \u043c\u043e\u0434\u043e\u0432\u0435. \u0422\u0435 \u0441\u0442\u043e\u044f\u0442 \u0432 %1$s"

    invoke-static {v0, v1}, Lorg/love2d/android/PortraitText;->t(Ljava/lang/String;Ljava/lang/String;)Lorg/love2d/android/PortraitText;

    move-result-object v0

    sput-object v0, Lorg/love2d/android/PortraitText;->STEAMODDED_INFO:Lorg/love2d/android/PortraitText;

    const-string v0, "Discord"

    invoke-static {v0, v0}, Lorg/love2d/android/PortraitText;->t(Ljava/lang/String;Ljava/lang/String;)Lorg/love2d/android/PortraitText;

    move-result-object v0

    sput-object v0, Lorg/love2d/android/PortraitText;->DISCORD:Lorg/love2d/android/PortraitText;

    const-string v0, "Shows your run in your Discord status."

    const-string v1, "\u041f\u043e\u043a\u0430\u0437\u0432\u0430 \u0438\u0433\u0440\u0430\u0442\u0430 \u0442\u0438 \u0432 \u0441\u0442\u0430\u0442\u0443\u0441\u0430 \u0432 Discord."

    invoke-static {v0, v1}, Lorg/love2d/android/PortraitText;->t(Ljava/lang/String;Ljava/lang/String;)Lorg/love2d/android/PortraitText;

    move-result-object v0

    sput-object v0, Lorg/love2d/android/PortraitText;->DISCORD_INFO:Lorg/love2d/android/PortraitText;

    const-string v0, "It needs a file that only Discord gives out. It is free, and you do this once:\n\n1. Open Discord\'s page with the button below and sign in.\n2. New Application: any name will do.\n3. In it, Discord Social SDK \u2192 Getting Started: fill in the form and press Submit.\n4. Then Downloads: the newest version, for C++.\n5. Come back here%1$s"

    const-string v1, "\u0422\u0440\u044f\u0431\u0432\u0430 \u0435\u0434\u0438\u043d \u0444\u0430\u0439\u043b, \u043a\u043e\u0439\u0442\u043e \u0434\u0430\u0432\u0430 \u0441\u0430\u043c\u043e Discord. \u0411\u0435\u0437\u043f\u043b\u0430\u0442\u043d\u043e \u0435 \u0438 \u0441\u0435 \u043f\u0440\u0430\u0432\u0438 \u0432\u0435\u0434\u043d\u044a\u0436:\n\n1. \u041e\u0442\u0432\u043e\u0440\u0438 \u0441\u0442\u0440\u0430\u043d\u0438\u0446\u0430\u0442\u0430 \u043d\u0430 Discord \u0441 \u0431\u0443\u0442\u043e\u043d\u0430 \u043e\u0442\u0434\u043e\u043b\u0443 \u0438 \u0432\u043b\u0435\u0437 \u0432 \u043f\u0440\u043e\u0444\u0438\u043b\u0430 \u0441\u0438.\n2. New Application: \u0438\u043c\u0435\u0442\u043e \u043c\u043e\u0436\u0435 \u0434\u0430 \u0435 \u0432\u0441\u044f\u043a\u0430\u043a\u0432\u043e.\n3. \u0412 \u043f\u0440\u0438\u043b\u043e\u0436\u0435\u043d\u0438\u0435\u0442\u043e: Discord Social SDK \u2192 Getting Started, \u043f\u043e\u043f\u044a\u043b\u043d\u0438 \u0444\u043e\u0440\u043c\u0430\u0442\u0430 \u0438 \u043d\u0430\u0442\u0438\u0441\u043d\u0438 Submit.\n4. \u041f\u043e\u0441\u043b\u0435 Downloads: \u043d\u0430\u0439-\u043d\u043e\u0432\u0430\u0442\u0430 \u0432\u0435\u0440\u0441\u0438\u044f, \u0437\u0430 C++.\n5. \u0412\u044a\u0440\u043d\u0438 \u0441\u0435 \u0442\u0443\u043a%1$s"

    invoke-static {v0, v1}, Lorg/love2d/android/PortraitText;->t(Ljava/lang/String;Ljava/lang/String;)Lorg/love2d/android/PortraitText;

    move-result-object v0

    sput-object v0, Lorg/love2d/android/PortraitText;->DISCORD_STEPS:Lorg/love2d/android/PortraitText;

    const-string v0, ": the launcher finds the file by itself."

    const-string v1, ": launcher-\u044a\u0442 \u0441\u0430\u043c \u043d\u0430\u043c\u0438\u0440\u0430 \u0444\u0430\u0439\u043b\u0430."

    invoke-static {v0, v1}, Lorg/love2d/android/PortraitText;->t(Ljava/lang/String;Ljava/lang/String;)Lorg/love2d/android/PortraitText;

    move-result-object v0

    sput-object v0, Lorg/love2d/android/PortraitText;->DISCORD_COMES:Lorg/love2d/android/PortraitText;

    const-string v0, " and choose the file."

    const-string v1, " \u0438 \u0438\u0437\u0431\u0435\u0440\u0438 \u0444\u0430\u0439\u043b\u0430."

    invoke-static {v0, v1}, Lorg/love2d/android/PortraitText;->t(Ljava/lang/String;Ljava/lang/String;)Lorg/love2d/android/PortraitText;

    move-result-object v0

    sput-object v0, Lorg/love2d/android/PortraitText;->DISCORD_PICK:Lorg/love2d/android/PortraitText;

    const-string v0, "Found in Downloads: %1$s"

    const-string v1, "\u041d\u0430\u043c\u0435\u0440\u0435\u043d \u0432 Downloads: %1$s"

    invoke-static {v0, v1}, Lorg/love2d/android/PortraitText;->t(Ljava/lang/String;Ljava/lang/String;)Lorg/love2d/android/PortraitText;

    move-result-object v0

    sput-object v0, Lorg/love2d/android/PortraitText;->DISCORD_FOUND:Lorg/love2d/android/PortraitText;

    const-string v0, "On. You can set it up in the game: Options \u2192 Settings \u2192 Discord."

    const-string v1, "\u0412\u043a\u043b\u044e\u0447\u0435\u043d \u0435. \u041d\u0430\u0441\u0442\u0440\u043e\u0439\u0432\u0430 \u0441\u0435 \u0432 \u0438\u0433\u0440\u0430\u0442\u0430: Options \u2192 Settings \u2192 Discord."

    invoke-static {v0, v1}, Lorg/love2d/android/PortraitText;->t(Ljava/lang/String;Ljava/lang/String;)Lorg/love2d/android/PortraitText;

    move-result-object v0

    sput-object v0, Lorg/love2d/android/PortraitText;->DISCORD_READY:Lorg/love2d/android/PortraitText;

    const-string v0, "Discord needs Android 10 or newer."

    const-string v1, "\u0417\u0430 Discord \u0442\u0440\u044f\u0431\u0432\u0430 Android 10 \u0438\u043b\u0438 \u043f\u043e-\u043d\u043e\u0432."

    invoke-static {v0, v1}, Lorg/love2d/android/PortraitText;->t(Ljava/lang/String;Ljava/lang/String;)Lorg/love2d/android/PortraitText;

    move-result-object v0

    sput-object v0, Lorg/love2d/android/PortraitText;->DISCORD_OLD:Lorg/love2d/android/PortraitText;

    const-string v0, "Open Discord\'s page"

    const-string v1, "\u041e\u0442\u0432\u043e\u0440\u0438 \u0441\u0442\u0440\u0430\u043d\u0438\u0446\u0430\u0442\u0430 \u043d\u0430 Discord"

    invoke-static {v0, v1}, Lorg/love2d/android/PortraitText;->t(Ljava/lang/String;Ljava/lang/String;)Lorg/love2d/android/PortraitText;

    move-result-object v0

    sput-object v0, Lorg/love2d/android/PortraitText;->OPEN_DISCORD:Lorg/love2d/android/PortraitText;

    const-string v0, "Choose the file"

    const-string v1, "\u0418\u0437\u0431\u0435\u0440\u0438 \u0444\u0430\u0439\u043b\u0430"

    invoke-static {v0, v1}, Lorg/love2d/android/PortraitText;->t(Ljava/lang/String;Ljava/lang/String;)Lorg/love2d/android/PortraitText;

    move-result-object v0

    sput-object v0, Lorg/love2d/android/PortraitText;->CHOOSE_DISCORD:Lorg/love2d/android/PortraitText;

    const-string v0, "Turn on Discord"

    const-string v1, "\u0412\u043a\u043b\u044e\u0447\u0438 Discord"

    invoke-static {v0, v1}, Lorg/love2d/android/PortraitText;->t(Ljava/lang/String;Ljava/lang/String;)Lorg/love2d/android/PortraitText;

    move-result-object v0

    sput-object v0, Lorg/love2d/android/PortraitText;->ENABLE_DISCORD:Lorg/love2d/android/PortraitText;

    const-string v0, "Turn off Discord"

    const-string v1, "\u0418\u0437\u043a\u043b\u044e\u0447\u0438 Discord"

    invoke-static {v0, v1}, Lorg/love2d/android/PortraitText;->t(Ljava/lang/String;Ljava/lang/String;)Lorg/love2d/android/PortraitText;

    move-result-object v0

    sput-object v0, Lorg/love2d/android/PortraitText;->REMOVE_DISCORD:Lorg/love2d/android/PortraitText;

    const-string v0, "Getting Discord ready\u2026 %1$s%%"

    const-string v1, "\u041f\u043e\u0434\u0433\u043e\u0442\u0432\u044f\u043c Discord\u2026 %1$s%%"

    invoke-static {v0, v1}, Lorg/love2d/android/PortraitText;->t(Ljava/lang/String;Ljava/lang/String;)Lorg/love2d/android/PortraitText;

    move-result-object v0

    sput-object v0, Lorg/love2d/android/PortraitText;->DISCORD_COPYING:Lorg/love2d/android/PortraitText;

    const-string v0, "This is not Discord\'s SDK for Android. In Downloads on Discord\'s page choose the C++ version."

    const-string v1, "\u0422\u043e\u0432\u0430 \u043d\u0435 \u0435 Discord SDK \u0437\u0430 Android. \u0412 Downloads \u043d\u0430 \u0441\u0442\u0440\u0430\u043d\u0438\u0446\u0430\u0442\u0430 \u043d\u0430 Discord \u0438\u0437\u0431\u0435\u0440\u0438 \u0432\u0435\u0440\u0441\u0438\u044f\u0442\u0430 \u0437\u0430 C++."

    invoke-static {v0, v1}, Lorg/love2d/android/PortraitText;->t(Ljava/lang/String;Ljava/lang/String;)Lorg/love2d/android/PortraitText;

    move-result-object v0

    sput-object v0, Lorg/love2d/android/PortraitText;->DISCORD_NOT_IT:Lorg/love2d/android/PortraitText;

    const-string v0, "The address in discord-sdk.env gives no access (code %1$s). Check the address and the key."

    const-string v1, "\u0410\u0434\u0440\u0435\u0441\u044a\u0442 \u0432 discord-sdk.env \u043d\u0435 \u0434\u0430\u0432\u0430 \u0434\u043e\u0441\u0442\u044a\u043f (\u043a\u043e\u0434 %1$s). \u041f\u0440\u043e\u0432\u0435\u0440\u0438 \u0430\u0434\u0440\u0435\u0441\u0430 \u0438 \u043a\u043b\u044e\u0447\u0430."

    invoke-static {v0, v1}, Lorg/love2d/android/PortraitText;->t(Ljava/lang/String;Ljava/lang/String;)Lorg/love2d/android/PortraitText;

    move-result-object v0

    sput-object v0, Lorg/love2d/android/PortraitText;->DISCORD_NO_ACCESS:Lorg/love2d/android/PortraitText;

    const-string v0, "The file is not the one discord-sdk.env describes: the SHA256 is different."

    const-string v1, "\u0424\u0430\u0439\u043b\u044a\u0442 \u043d\u0435 \u0435 \u0442\u043e\u0437\u0438, \u043a\u043e\u0439\u0442\u043e \u043e\u043f\u0438\u0441\u0432\u0430 discord-sdk.env: SHA256 \u0435 \u0440\u0430\u0437\u043b\u0438\u0447\u0435\u043d."

    invoke-static {v0, v1}, Lorg/love2d/android/PortraitText;->t(Ljava/lang/String;Ljava/lang/String;)Lorg/love2d/android/PortraitText;

    move-result-object v0

    sput-object v0, Lorg/love2d/android/PortraitText;->DISCORD_OTHER_SDK:Lorg/love2d/android/PortraitText;

    const-string v0, "Your progress"

    const-string v1, "\u0422\u0432\u043e\u044f\u0442 \u043d\u0430\u043f\u0440\u0435\u0434\u044a\u043a"

    invoke-static {v0, v1}, Lorg/love2d/android/PortraitText;->t(Ljava/lang/String;Ljava/lang/String;)Lorg/love2d/android/PortraitText;

    move-result-object v0

    sput-object v0, Lorg/love2d/android/PortraitText;->SAVE:Lorg/love2d/android/PortraitText;

    const-string v0, "Bring a save from Google Takeout or a zipped Steam save folder."

    const-string v1, "\u0412\u043d\u0435\u0441\u0438 \u0437\u0430\u043f\u0438\u0441 \u043e\u0442 Google Takeout \u0438\u043b\u0438 \u0430\u0440\u0445\u0438\u0432\u0438\u0440\u0430\u043d\u0430 (.zip) \u043f\u0430\u043f\u043a\u0430 \u0441\u044a\u0441 \u0437\u0430\u043f\u0438\u0441\u0438 \u043e\u0442 Steam."

    invoke-static {v0, v1}, Lorg/love2d/android/PortraitText;->t(Ljava/lang/String;Ljava/lang/String;)Lorg/love2d/android/PortraitText;

    move-result-object v0

    sput-object v0, Lorg/love2d/android/PortraitText;->SAVE_INFO:Lorg/love2d/android/PortraitText;

    const-string v0, "Choose a save"

    const-string v1, "\u0418\u0437\u0431\u0435\u0440\u0438 \u0437\u0430\u043f\u0438\u0441"

    invoke-static {v0, v1}, Lorg/love2d/android/PortraitText;->t(Ljava/lang/String;Ljava/lang/String;)Lorg/love2d/android/PortraitText;

    move-result-object v0

    sput-object v0, Lorg/love2d/android/PortraitText;->CHOOSE_SAVE:Lorg/love2d/android/PortraitText;

    const-string v0, "Ready to import: profile %1$s"

    const-string v1, "\u0413\u043e\u0442\u043e\u0432 \u0437\u0430 \u0432\u043d\u0430\u0441\u044f\u043d\u0435: \u043f\u0440\u043e\u0444\u0438\u043b %1$s"

    invoke-static {v0, v1}, Lorg/love2d/android/PortraitText;->t(Ljava/lang/String;Ljava/lang/String;)Lorg/love2d/android/PortraitText;

    move-result-object v0

    sput-object v0, Lorg/love2d/android/PortraitText;->SAVE_CHOSEN:Lorg/love2d/android/PortraitText;

    const-string v0, "No Balatro save in this file."

    const-string v1, "\u0412 \u0442\u043e\u0437\u0438 \u0444\u0430\u0439\u043b \u043d\u044f\u043c\u0430 \u0437\u0430\u043f\u0438\u0441 \u043e\u0442 Balatro."

    invoke-static {v0, v1}, Lorg/love2d/android/PortraitText;->t(Ljava/lang/String;Ljava/lang/String;)Lorg/love2d/android/PortraitText;

    move-result-object v0

    sput-object v0, Lorg/love2d/android/PortraitText;->NO_SAVE:Lorg/love2d/android/PortraitText;

    const-string v0, "Install"

    const-string v1, "\u0418\u043d\u0441\u0442\u0430\u043b\u0438\u0440\u0430\u0439"

    invoke-static {v0, v1}, Lorg/love2d/android/PortraitText;->t(Ljava/lang/String;Ljava/lang/String;)Lorg/love2d/android/PortraitText;

    move-result-object v0

    sput-object v0, Lorg/love2d/android/PortraitText;->INSTALL:Lorg/love2d/android/PortraitText;

    const-string v0, "Play"

    const-string v1, "\u0418\u0433\u0440\u0430\u0439"

    invoke-static {v0, v1}, Lorg/love2d/android/PortraitText;->t(Ljava/lang/String;Ljava/lang/String;)Lorg/love2d/android/PortraitText;

    move-result-object v0

    sput-object v0, Lorg/love2d/android/PortraitText;->PLAY:Lorg/love2d/android/PortraitText;

    const-string v0, "Copying the file\u2026 %1$s%%"

    const-string v1, "\u041a\u043e\u043f\u0438\u0440\u0430\u043c \u0444\u0430\u0439\u043b\u0430\u2026 %1$s%%"

    invoke-static {v0, v1}, Lorg/love2d/android/PortraitText;->t(Ljava/lang/String;Ljava/lang/String;)Lorg/love2d/android/PortraitText;

    move-result-object v0

    sput-object v0, Lorg/love2d/android/PortraitText;->COPYING:Lorg/love2d/android/PortraitText;

    const-string v0, "Installing\u2026 %1$s%%"

    const-string v1, "\u0418\u043d\u0441\u0442\u0430\u043b\u0438\u0440\u0430\u043c\u2026 %1$s%%"

    invoke-static {v0, v1}, Lorg/love2d/android/PortraitText;->t(Ljava/lang/String;Ljava/lang/String;)Lorg/love2d/android/PortraitText;

    move-result-object v0

    sput-object v0, Lorg/love2d/android/PortraitText;->INSTALLING:Lorg/love2d/android/PortraitText;

    const-string v0, "Updating\u2026 %1$s%%"

    const-string v1, "\u041e\u0431\u043d\u043e\u0432\u044f\u0432\u0430\u043c\u2026 %1$s%%"

    invoke-static {v0, v1}, Lorg/love2d/android/PortraitText;->t(Ljava/lang/String;Ljava/lang/String;)Lorg/love2d/android/PortraitText;

    move-result-object v0

    sput-object v0, Lorg/love2d/android/PortraitText;->UPDATING:Lorg/love2d/android/PortraitText;

    const-string v0, "Ready."

    const-string v1, "\u0413\u043e\u0442\u043e\u0432\u043e."

    invoke-static {v0, v1}, Lorg/love2d/android/PortraitText;->t(Ljava/lang/String;Ljava/lang/String;)Lorg/love2d/android/PortraitText;

    move-result-object v0

    sput-object v0, Lorg/love2d/android/PortraitText;->DONE:Lorg/love2d/android/PortraitText;

    const-string v0, "Ready. You already have Steamodded in the mod folder, so it was left as it is."

    const-string v1, "\u0413\u043e\u0442\u043e\u0432\u043e. \u0412\u0435\u0447\u0435 \u0438\u043c\u0430\u0448 Steamodded \u0432 \u043f\u0430\u043f\u043a\u0430\u0442\u0430 \u0437\u0430 \u043c\u043e\u0434\u043e\u0432\u0435, \u0437\u0430\u0442\u043e\u0432\u0430 \u043e\u0441\u0442\u0430\u043d\u0430 \u043a\u0430\u043a\u0442\u043e \u0435."

    invoke-static {v0, v1}, Lorg/love2d/android/PortraitText;->t(Ljava/lang/String;Ljava/lang/String;)Lorg/love2d/android/PortraitText;

    move-result-object v0

    sput-object v0, Lorg/love2d/android/PortraitText;->OWN_STEAMODDED:Lorg/love2d/android/PortraitText;

    const-string v0, "That did not work: %1$s"

    const-string v1, "\u041d\u0435 \u0441\u0435 \u043f\u043e\u043b\u0443\u0447\u0438: %1$s"

    invoke-static {v0, v1}, Lorg/love2d/android/PortraitText;->t(Ljava/lang/String;Ljava/lang/String;)Lorg/love2d/android/PortraitText;

    move-result-object v0

    sput-object v0, Lorg/love2d/android/PortraitText;->FAILED:Lorg/love2d/android/PortraitText;

    const-string v0, "%1$s is not Balatro."

    const-string v1, "%1$s \u043d\u0435 \u0435 Balatro."

    invoke-static {v0, v1}, Lorg/love2d/android/PortraitText;->t(Ljava/lang/String;Ljava/lang/String;)Lorg/love2d/android/PortraitText;

    move-result-object v0

    sput-object v0, Lorg/love2d/android/PortraitText;->NOT_BALATRO:Lorg/love2d/android/PortraitText;

    const-string v0, "This Balatro is version %1$s, and this app is made for %2$s. Look for an update of the app."

    const-string v1, "\u0422\u043e\u0432\u0430 Balatro \u0435 \u0432\u0435\u0440\u0441\u0438\u044f %1$s, \u0430 \u043f\u0440\u0438\u043b\u043e\u0436\u0435\u043d\u0438\u0435\u0442\u043e \u0435 \u043d\u0430\u043f\u0440\u0430\u0432\u0435\u043d\u043e \u0437\u0430 %2$s. \u041f\u043e\u0442\u044a\u0440\u0441\u0438 \u043e\u0431\u043d\u043e\u0432\u043b\u0435\u043d\u0438\u0435 \u043d\u0430 \u043f\u0440\u0438\u043b\u043e\u0436\u0435\u043d\u0438\u0435\u0442\u043e."

    invoke-static {v0, v1}, Lorg/love2d/android/PortraitText;->t(Ljava/lang/String;Ljava/lang/String;)Lorg/love2d/android/PortraitText;

    move-result-object v0

    sput-object v0, Lorg/love2d/android/PortraitText;->OTHER_VERSION:Lorg/love2d/android/PortraitText;

    const-string v0, "The Balatro it was installed from is no longer on this phone. Choose one to update, or keep playing."

    const-string v1, "Balatro, \u043e\u0442 \u043a\u043e\u0435\u0442\u043e \u0435 \u0438\u043d\u0441\u0442\u0430\u043b\u0438\u0440\u0430\u043d\u0430 \u0438\u0433\u0440\u0430\u0442\u0430, \u0432\u0435\u0447\u0435 \u043d\u0435 \u0435 \u043d\u0430 \u0442\u0435\u043b\u0435\u0444\u043e\u043d\u0430. \u0418\u0437\u0431\u0435\u0440\u0438 \u0434\u0440\u0443\u0433\u043e, \u0437\u0430 \u0434\u0430 \u043e\u0431\u043d\u043e\u0432\u0438\u0448, \u0438\u043b\u0438 \u043f\u0440\u043e\u0434\u044a\u043b\u0436\u0438 \u0434\u0430 \u0438\u0433\u0440\u0430\u0435\u0448."

    invoke-static {v0, v1}, Lorg/love2d/android/PortraitText;->t(Ljava/lang/String;Ljava/lang/String;)Lorg/love2d/android/PortraitText;

    move-result-object v0

    sput-object v0, Lorg/love2d/android/PortraitText;->GAME_GONE:Lorg/love2d/android/PortraitText;

    return-void
.end method

.method private constructor <init>(Ljava/lang/String;Ljava/lang/String;)V
    .locals 0

    invoke-direct {p0}, Ljava/lang/Object;-><init>()V

    iput-object p1, p0, Lorg/love2d/android/PortraitText;->en:Ljava/lang/String;

    iput-object p2, p0, Lorg/love2d/android/PortraitText;->bg:Ljava/lang/String;

    return-void
.end method

.method private static t(Ljava/lang/String;Ljava/lang/String;)Lorg/love2d/android/PortraitText;
    .locals 1

    new-instance v0, Lorg/love2d/android/PortraitText;

    invoke-direct {v0, p0, p1}, Lorg/love2d/android/PortraitText;-><init>(Ljava/lang/String;Ljava/lang/String;)V

    return-object v0
.end method

# virtual methods
.method varargs get([Ljava/lang/Object;)Ljava/lang/String;
    .locals 2

    invoke-static {}, Ljava/util/Locale;->getDefault()Ljava/util/Locale;

    move-result-object v0

    invoke-virtual {v0}, Ljava/util/Locale;->getLanguage()Ljava/lang/String;

    move-result-object v0

    const-string v1, "bg"

    invoke-virtual {v0, v1}, Ljava/lang/String;->equals(Ljava/lang/Object;)Z

    move-result v0

    if-eqz v0, :cond_0

    iget-object v0, p0, Lorg/love2d/android/PortraitText;->bg:Ljava/lang/String;

    goto :goto_0

    :cond_0
    iget-object v0, p0, Lorg/love2d/android/PortraitText;->en:Ljava/lang/String;

    :goto_0
    array-length v1, p1

    if-nez v1, :cond_1

    return-object v0

    :cond_1
    invoke-static {v0, p1}, Ljava/lang/String;->format(Ljava/lang/String;[Ljava/lang/Object;)Ljava/lang/String;

    move-result-object p1

    return-object p1
.end method
