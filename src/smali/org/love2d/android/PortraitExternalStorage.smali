.class public final Lorg/love2d/android/PortraitExternalStorage;
.super Ljava/lang/Object;

# static fields
.field public static final ASK:I = 0x1

.field private static final DECLINED:Ljava/lang/String; = "storage_private"

.field public static final LOST:I = 0x2

.field public static final MOVE:I = 0x3

.field public static final READY:I = 0x0

.field static final TAG:Ljava/lang/String; = "BalatroPortrait"

.field public static final TWO_SAVES:I = 0x4

# direct methods
.method private constructor <init>()V
    .locals 0

    invoke-direct {p0}, Ljava/lang/Object;-><init>()V

    return-void
.end method

.method public static adopt(Landroid/content/Context;)V
    .locals 11
    .annotation system Ldalvik/annotation/Throws;
        value = {
            Ljava/io/IOException;
        }
    .end annotation

    new-instance v0, Ljava/io/File;

    invoke-static {p0}, Lorg/love2d/android/PortraitExternalStorage;->saveRoot(Landroid/content/Context;)Ljava/io/File;

    move-result-object v1

    const-string v2, "portrait_launcher"

    invoke-direct {v0, v1, v2}, Ljava/io/File;-><init>(Ljava/io/File;Ljava/lang/String;)V

    invoke-virtual {v0}, Ljava/io/File;->isDirectory()Z

    move-result v1

    if-eqz v1, :cond_0

    invoke-static {p0}, Lorg/love2d/android/PortraitExternalStorage;->launcher(Landroid/content/Context;)Ljava/io/File;

    move-result-object v1

    invoke-static {v0, v1}, Lorg/love2d/android/PortraitExternalStorage;->rename(Ljava/io/File;Ljava/io/File;)V

    :cond_0
    invoke-static {p0}, Lorg/love2d/android/PortraitExternalStorage;->saves(Landroid/content/Context;)Ljava/io/File;

    move-result-object v0

    const-string v1, "app_process64"

    const-string v2, "app_process32"

    filled-new-array {v1, v2}, [Ljava/lang/String;

    move-result-object v1

    const/4 v2, 0x0

    const/4 v3, 0x0

    :goto_0
    const/4 v4, 0x2

    if-ge v3, v4, :cond_8

    aget-object v4, v1, v3

    new-instance v5, Ljava/io/File;

    invoke-static {p0}, Lorg/love2d/android/PortraitExternalStorage;->saveRoot(Landroid/content/Context;)Ljava/io/File;

    move-result-object v6

    invoke-direct {v5, v6, v4}, Ljava/io/File;-><init>(Ljava/io/File;Ljava/lang/String;)V

    invoke-virtual {v5}, Ljava/io/File;->isDirectory()Z

    move-result v4

    if-nez v4, :cond_1

    goto :goto_3

    :cond_1
    invoke-static {v0}, Lorg/love2d/android/PortraitExternalStorage;->isLink(Ljava/io/File;)Z

    move-result v4

    if-eqz v4, :cond_3

    invoke-virtual {v0}, Ljava/io/File;->delete()Z

    move-result v4

    if-eqz v4, :cond_2

    goto :goto_2

    :cond_2
    new-instance p0, Ljava/io/IOException;

    new-instance v1, Ljava/lang/StringBuilder;

    const-string v2, "cannot remove "

    invoke-direct {v1, v2}, Ljava/lang/StringBuilder;-><init>(Ljava/lang/String;)V

    invoke-virtual {v1, v0}, Ljava/lang/StringBuilder;->append(Ljava/lang/Object;)Ljava/lang/StringBuilder;

    invoke-virtual {v1}, Ljava/lang/StringBuilder;->toString()Ljava/lang/String;

    move-result-object v0

    invoke-direct {p0, v0}, Ljava/io/IOException;-><init>(Ljava/lang/String;)V

    throw p0

    :cond_3
    invoke-virtual {v0}, Ljava/io/File;->isDirectory()Z

    move-result v4

    if-eqz v4, :cond_6

    invoke-static {v0}, Lorg/love2d/android/PortraitExternalStorage;->lastPlayed(Ljava/io/File;)J

    move-result-wide v6

    invoke-static {v5}, Lorg/love2d/android/PortraitExternalStorage;->lastPlayed(Ljava/io/File;)J

    move-result-wide v8

    cmp-long v4, v6, v8

    if-lez v4, :cond_4

    move-object v4, v5

    goto :goto_1

    :cond_4
    move-object v4, v0

    :goto_1
    invoke-static {v4}, Lorg/love2d/android/PortraitExternalStorage;->lastPlayed(Ljava/io/File;)J

    move-result-wide v6

    const-wide/16 v8, 0x0

    cmp-long v10, v6, v8

    if-lez v10, :cond_5

    invoke-static {p0}, Lorg/love2d/android/PortraitExternalStorage;->freshBackup(Landroid/content/Context;)Ljava/io/File;

    move-result-object v6

    invoke-static {v4, v6, v2}, Lorg/love2d/android/PortraitExternalStorage;->copyTree(Ljava/io/File;Ljava/io/File;Z)V

    :cond_5
    invoke-static {v4}, Lorg/love2d/android/PortraitExternalStorage;->deleteTree(Ljava/io/File;)V

    :cond_6
    :goto_2
    invoke-virtual {v5}, Ljava/io/File;->isDirectory()Z

    move-result v4

    if-eqz v4, :cond_7

    invoke-static {v5, v0}, Lorg/love2d/android/PortraitExternalStorage;->rename(Ljava/io/File;Ljava/io/File;)V

    :cond_7
    :goto_3
    add-int/lit8 v3, v3, 0x1

    goto :goto_0

    :cond_8
    return-void
.end method

.method private static backups(Landroid/content/Context;)Ljava/io/File;
    .locals 2

    new-instance v0, Ljava/io/File;

    invoke-static {p0}, Lorg/love2d/android/PortraitExternalStorage;->saveRoot(Landroid/content/Context;)Ljava/io/File;

    move-result-object p0

    const-string v1, "backups"

    invoke-direct {v0, p0, v1}, Ljava/io/File;-><init>(Ljava/io/File;Ljava/lang/String;)V

    return-object v0
.end method

.method static copyTree(Ljava/io/File;Ljava/io/File;Z)V
    .locals 7
    .annotation system Ldalvik/annotation/Throws;
        value = {
            Ljava/io/IOException;
        }
    .end annotation

    invoke-static {p1}, Lorg/love2d/android/PortraitExternalStorage;->mkdirs(Ljava/io/File;)V

    invoke-virtual {p0}, Ljava/io/File;->listFiles()[Ljava/io/File;

    move-result-object v0

    if-eqz v0, :cond_5

    array-length v1, v0

    const/4 v2, 0x0

    :goto_0
    if-ge v2, v1, :cond_4

    aget-object v3, v0, v2

    new-instance v4, Ljava/io/File;

    invoke-virtual {v3}, Ljava/io/File;->getName()Ljava/lang/String;

    move-result-object v5

    invoke-direct {v4, p1, v5}, Ljava/io/File;-><init>(Ljava/io/File;Ljava/lang/String;)V

    invoke-virtual {v3}, Ljava/io/File;->isDirectory()Z

    move-result v5

    if-eqz v5, :cond_1

    if-eqz p2, :cond_0

    invoke-virtual {p0}, Ljava/io/File;->getName()Ljava/lang/String;

    move-result-object v5

    const-string v6, "Mods"

    invoke-virtual {v5, v6}, Ljava/lang/String;->equals(Ljava/lang/Object;)Z

    move-result v5

    if-eqz v5, :cond_0

    invoke-virtual {v4}, Ljava/io/File;->exists()Z

    move-result v5

    if-nez v5, :cond_3

    :cond_0
    invoke-static {v3, v4, p2}, Lorg/love2d/android/PortraitExternalStorage;->copyTree(Ljava/io/File;Ljava/io/File;Z)V

    goto :goto_1

    :cond_1
    if-eqz p2, :cond_2

    invoke-virtual {v4}, Ljava/io/File;->exists()Z

    move-result v5

    if-nez v5, :cond_3

    :cond_2
    invoke-static {v3, v4}, Lorg/love2d/android/PortraitFiles;->copy(Ljava/io/File;Ljava/io/File;)V

    :cond_3
    :goto_1
    add-int/lit8 v2, v2, 0x1

    goto :goto_0

    :cond_4
    return-void

    :cond_5
    new-instance p1, Ljava/io/IOException;

    new-instance p2, Ljava/lang/StringBuilder;

    const-string v0, "cannot read "

    invoke-direct {p2, v0}, Ljava/lang/StringBuilder;-><init>(Ljava/lang/String;)V

    invoke-virtual {p2, p0}, Ljava/lang/StringBuilder;->append(Ljava/lang/Object;)Ljava/lang/StringBuilder;

    invoke-virtual {p2}, Ljava/lang/StringBuilder;->toString()Ljava/lang/String;

    move-result-object p0

    invoke-direct {p1, p0}, Ljava/io/IOException;-><init>(Ljava/lang/String;)V

    throw p1
.end method

.method static deleteTree(Ljava/io/File;)V
    .locals 5
    .annotation system Ldalvik/annotation/Throws;
        value = {
            Ljava/io/IOException;
        }
    .end annotation

    invoke-static {p0}, Lorg/love2d/android/PortraitExternalStorage;->isLink(Ljava/io/File;)Z

    move-result v0

    const-string v1, "cannot delete "

    if-eqz v0, :cond_1

    invoke-virtual {p0}, Ljava/io/File;->delete()Z

    move-result v0

    if-eqz v0, :cond_0

    goto :goto_1

    :cond_0
    new-instance v0, Ljava/io/IOException;

    new-instance v2, Ljava/lang/StringBuilder;

    invoke-direct {v2, v1}, Ljava/lang/StringBuilder;-><init>(Ljava/lang/String;)V

    invoke-virtual {v2, p0}, Ljava/lang/StringBuilder;->append(Ljava/lang/Object;)Ljava/lang/StringBuilder;

    invoke-virtual {v2}, Ljava/lang/StringBuilder;->toString()Ljava/lang/String;

    move-result-object p0

    invoke-direct {v0, p0}, Ljava/io/IOException;-><init>(Ljava/lang/String;)V

    throw v0

    :cond_1
    invoke-virtual {p0}, Ljava/io/File;->listFiles()[Ljava/io/File;

    move-result-object v0

    if-eqz v0, :cond_2

    array-length v2, v0

    const/4 v3, 0x0

    :goto_0
    if-ge v3, v2, :cond_2

    aget-object v4, v0, v3

    invoke-static {v4}, Lorg/love2d/android/PortraitExternalStorage;->deleteTree(Ljava/io/File;)V

    add-int/lit8 v3, v3, 0x1

    goto :goto_0

    :cond_2
    invoke-virtual {p0}, Ljava/io/File;->exists()Z

    move-result v0

    if-eqz v0, :cond_4

    invoke-virtual {p0}, Ljava/io/File;->delete()Z

    move-result v0

    if-eqz v0, :cond_3

    goto :goto_1

    :cond_3
    new-instance v0, Ljava/io/IOException;

    new-instance v2, Ljava/lang/StringBuilder;

    invoke-direct {v2, v1}, Ljava/lang/StringBuilder;-><init>(Ljava/lang/String;)V

    invoke-virtual {v2, p0}, Ljava/lang/StringBuilder;->append(Ljava/lang/Object;)Ljava/lang/StringBuilder;

    invoke-virtual {v2}, Ljava/lang/StringBuilder;->toString()Ljava/lang/String;

    move-result-object p0

    invoke-direct {v0, p0}, Ljava/io/IOException;-><init>(Ljava/lang/String;)V

    throw v0

    :cond_4
    :goto_1
    return-void
.end method

.method static freshBackup(Landroid/content/Context;)Ljava/io/File;
    .locals 5

    invoke-static {}, Lorg/love2d/android/PortraitExternalStorage;->hasAccess()Z

    move-result v0

    if-eqz v0, :cond_0

    invoke-static {}, Lorg/love2d/android/PortraitExternalStorage;->sharedBackups()Ljava/io/File;

    move-result-object p0

    goto :goto_0

    :cond_0
    invoke-static {p0}, Lorg/love2d/android/PortraitExternalStorage;->backups(Landroid/content/Context;)Ljava/io/File;

    move-result-object p0

    :goto_0
    new-instance v0, Ljava/text/SimpleDateFormat;

    const-string v1, "yyyy-MM-dd_HH-mm-ss"

    sget-object v2, Ljava/util/Locale;->US:Ljava/util/Locale;

    invoke-direct {v0, v1, v2}, Ljava/text/SimpleDateFormat;-><init>(Ljava/lang/String;Ljava/util/Locale;)V

    new-instance v1, Ljava/util/Date;

    invoke-direct {v1}, Ljava/util/Date;-><init>()V

    invoke-virtual {v0, v1}, Ljava/text/SimpleDateFormat;->format(Ljava/util/Date;)Ljava/lang/String;

    move-result-object v0

    new-instance v1, Ljava/io/File;

    invoke-direct {v1, p0, v0}, Ljava/io/File;-><init>(Ljava/io/File;Ljava/lang/String;)V

    const/4 v2, 0x2

    :goto_1
    invoke-virtual {v1}, Ljava/io/File;->exists()Z

    move-result v3

    if-eqz v3, :cond_1

    new-instance v1, Ljava/io/File;

    new-instance v3, Ljava/lang/StringBuilder;

    invoke-direct {v3}, Ljava/lang/StringBuilder;-><init>()V

    invoke-virtual {v3, v0}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    const-string v4, "_"

    invoke-virtual {v3, v4}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    invoke-virtual {v3, v2}, Ljava/lang/StringBuilder;->append(I)Ljava/lang/StringBuilder;

    invoke-virtual {v3}, Ljava/lang/StringBuilder;->toString()Ljava/lang/String;

    move-result-object v3

    invoke-direct {v1, p0, v3}, Ljava/io/File;-><init>(Ljava/io/File;Ljava/lang/String;)V

    add-int/lit8 v2, v2, 0x1

    goto :goto_1

    :cond_1
    return-object v1
.end method

.method public static guard(Landroid/app/Activity;)V
    .locals 2

    invoke-static {p0}, Lorg/love2d/android/PortraitExternalStorage;->state(Landroid/content/Context;)I

    move-result v0

    const/4 v1, 0x2

    if-eq v0, v1, :cond_0

    return-void

    :cond_0
    new-instance v0, Landroid/content/Intent;

    invoke-direct {v0}, Landroid/content/Intent;-><init>()V

    const-string v1, "org.love2d.android.PortraitStorageGate"

    invoke-virtual {v0, p0, v1}, Landroid/content/Intent;->setClassName(Landroid/content/Context;Ljava/lang/String;)Landroid/content/Intent;

    move-result-object v0

    const v1, 0x10008000

    invoke-virtual {v0, v1}, Landroid/content/Intent;->addFlags(I)Landroid/content/Intent;

    move-result-object v0

    invoke-virtual {p0, v0}, Landroid/app/Activity;->startActivity(Landroid/content/Intent;)V

    invoke-static {}, Landroid/os/Process;->myPid()I

    move-result p0

    invoke-static {p0}, Landroid/os/Process;->killProcess(I)V

    return-void
.end method

.method public static hasAccess()Z
    .locals 1

    invoke-static {}, Lorg/love2d/android/PortraitExternalStorage;->isSupported()Z

    move-result v0

    if-eqz v0, :cond_0

    invoke-static {}, Landroid/os/Environment;->isExternalStorageManager()Z

    move-result v0

    if-eqz v0, :cond_0

    const/4 v0, 0x1

    return v0

    :cond_0
    const/4 v0, 0x0

    return v0
.end method

.method static inDocuments(Landroid/content/Context;)Z
    .locals 1

    invoke-static {}, Lorg/love2d/android/PortraitExternalStorage;->hasAccess()Z

    move-result v0

    if-eqz v0, :cond_0

    invoke-static {p0}, Lorg/love2d/android/PortraitExternalStorage;->state(Landroid/content/Context;)I

    move-result p0

    if-nez p0, :cond_0

    const/4 p0, 0x1

    return p0

    :cond_0
    const/4 p0, 0x0

    return p0
.end method

.method private static isLink(Ljava/io/File;)Z
    .locals 0

    :try_start_0
    invoke-virtual {p0}, Ljava/io/File;->getPath()Ljava/lang/String;

    move-result-object p0

    invoke-static {p0}, Landroid/system/Os;->lstat(Ljava/lang/String;)Landroid/system/StructStat;

    move-result-object p0

    iget p0, p0, Landroid/system/StructStat;->st_mode:I

    invoke-static {p0}, Landroid/system/OsConstants;->S_ISLNK(I)Z

    move-result p0
    :try_end_0
    .catch Ljava/lang/Exception; {:try_start_0 .. :try_end_0} :catch_0

    return p0

    :catch_0
    const/4 p0, 0x0

    return p0
.end method

.method public static isSupported()Z
    .locals 2

    sget v0, Landroid/os/Build$VERSION;->SDK_INT:I

    const/16 v1, 0x1e

    if-lt v0, v1, :cond_0

    const/4 v0, 0x1

    return v0

    :cond_0
    const/4 v0, 0x0

    return v0
.end method

.method private static kept(Landroid/content/Context;)Ljava/io/File;
    .locals 2

    new-instance v0, Ljava/io/File;

    invoke-virtual {p0}, Landroid/content/Context;->getFilesDir()Ljava/io/File;

    move-result-object p0

    const-string v1, "game.before-documents"

    invoke-direct {v0, p0, v1}, Ljava/io/File;-><init>(Ljava/io/File;Ljava/lang/String;)V

    return-object v0
.end method

.method private static lastPlayed(Ljava/io/File;)J
    .locals 6

    const-wide/16 v0, 0x0

    const/4 v2, 0x1

    :goto_0
    const/4 v3, 0x3

    if-gt v2, v3, :cond_0

    new-instance v3, Ljava/io/File;

    new-instance v4, Ljava/lang/StringBuilder;

    invoke-direct {v4}, Ljava/lang/StringBuilder;-><init>()V

    invoke-virtual {v4, v2}, Ljava/lang/StringBuilder;->append(I)Ljava/lang/StringBuilder;

    const-string v5, "/profile.jkr"

    invoke-virtual {v4, v5}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    invoke-virtual {v4}, Ljava/lang/StringBuilder;->toString()Ljava/lang/String;

    move-result-object v4

    invoke-direct {v3, p0, v4}, Ljava/io/File;-><init>(Ljava/io/File;Ljava/lang/String;)V

    invoke-virtual {v3}, Ljava/io/File;->lastModified()J

    move-result-wide v3

    invoke-static {v0, v1, v3, v4}, Ljava/lang/Math;->max(JJ)J

    move-result-wide v0

    add-int/lit8 v2, v2, 0x1

    goto :goto_0

    :cond_0
    return-wide v0
.end method

.method public static lastPlayedHere(Landroid/content/Context;)J
    .locals 2

    invoke-static {p0}, Lorg/love2d/android/PortraitExternalStorage;->saves(Landroid/content/Context;)Ljava/io/File;

    move-result-object p0

    invoke-static {p0}, Lorg/love2d/android/PortraitExternalStorage;->lastPlayed(Ljava/io/File;)J

    move-result-wide v0

    return-wide v0
.end method

.method public static lastPlayedInDocuments()J
    .locals 2

    invoke-static {}, Lorg/love2d/android/PortraitExternalStorage;->sharedSaves()Ljava/io/File;

    move-result-object v0

    invoke-static {v0}, Lorg/love2d/android/PortraitExternalStorage;->lastPlayed(Ljava/io/File;)J

    move-result-wide v0

    return-wide v0
.end method

.method static launcher(Landroid/content/Context;)Ljava/io/File;
    .locals 2

    new-instance v0, Ljava/io/File;

    invoke-virtual {p0}, Landroid/content/Context;->getFilesDir()Ljava/io/File;

    move-result-object p0

    const-string v1, "portrait_launcher"

    invoke-direct {v0, p0, v1}, Ljava/io/File;-><init>(Ljava/io/File;Ljava/lang/String;)V

    return-object v0
.end method

.method private static leadsTo(Ljava/io/File;Ljava/io/File;)Z
    .locals 2

    const/4 v0, 0x0

    :try_start_0
    invoke-static {p0}, Lorg/love2d/android/PortraitExternalStorage;->isLink(Ljava/io/File;)Z

    move-result v1

    if-eqz v1, :cond_0

    invoke-virtual {p1}, Ljava/io/File;->isDirectory()Z

    move-result v1

    if-eqz v1, :cond_0

    invoke-virtual {p0}, Ljava/io/File;->getCanonicalPath()Ljava/lang/String;

    move-result-object p0

    invoke-virtual {p1}, Ljava/io/File;->getCanonicalPath()Ljava/lang/String;

    move-result-object p1

    invoke-virtual {p0, p1}, Ljava/lang/String;->equals(Ljava/lang/Object;)Z

    move-result p0
    :try_end_0
    .catch Ljava/io/IOException; {:try_start_0 .. :try_end_0} :catch_0

    if-eqz p0, :cond_0

    const/4 p0, 0x1

    return p0

    :catch_0
    :cond_0
    return v0
.end method

.method private static link(Ljava/io/File;Ljava/io/File;)V
    .locals 3
    .annotation system Ldalvik/annotation/Throws;
        value = {
            Ljava/io/IOException;
        }
    .end annotation

    invoke-static {p1}, Lorg/love2d/android/PortraitExternalStorage;->mkdirs(Ljava/io/File;)V

    invoke-virtual {p0}, Ljava/io/File;->getParentFile()Ljava/io/File;

    move-result-object v0

    invoke-static {v0}, Lorg/love2d/android/PortraitExternalStorage;->mkdirs(Ljava/io/File;)V

    invoke-static {p0}, Lorg/love2d/android/PortraitExternalStorage;->isLink(Ljava/io/File;)Z

    move-result v0

    if-eqz v0, :cond_1

    invoke-virtual {p0}, Ljava/io/File;->delete()Z

    move-result v0

    if-eqz v0, :cond_0

    goto :goto_0

    :cond_0
    new-instance p1, Ljava/io/IOException;

    new-instance v0, Ljava/lang/StringBuilder;

    const-string v1, "cannot replace "

    invoke-direct {v0, v1}, Ljava/lang/StringBuilder;-><init>(Ljava/lang/String;)V

    invoke-virtual {v0, p0}, Ljava/lang/StringBuilder;->append(Ljava/lang/Object;)Ljava/lang/StringBuilder;

    invoke-virtual {v0}, Ljava/lang/StringBuilder;->toString()Ljava/lang/String;

    move-result-object p0

    invoke-direct {p1, p0}, Ljava/io/IOException;-><init>(Ljava/lang/String;)V

    throw p1

    :cond_1
    :goto_0
    :try_start_0
    invoke-virtual {p1}, Ljava/io/File;->getPath()Ljava/lang/String;

    move-result-object p1

    invoke-virtual {p0}, Ljava/io/File;->getPath()Ljava/lang/String;

    move-result-object v0

    invoke-static {p1, v0}, Landroid/system/Os;->symlink(Ljava/lang/String;Ljava/lang/String;)V
    :try_end_0
    .catch Ljava/lang/Exception; {:try_start_0 .. :try_end_0} :catch_0

    return-void

    :catch_0
    move-exception p1

    new-instance v0, Ljava/io/IOException;

    new-instance v1, Ljava/lang/StringBuilder;

    const-string v2, "cannot link "

    invoke-direct {v1, v2}, Ljava/lang/StringBuilder;-><init>(Ljava/lang/String;)V

    invoke-virtual {v1, p0}, Ljava/lang/StringBuilder;->append(Ljava/lang/Object;)Ljava/lang/StringBuilder;

    const-string p0, ": "

    invoke-virtual {v1, p0}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    invoke-virtual {p1}, Ljava/lang/Exception;->getMessage()Ljava/lang/String;

    move-result-object p0

    invoke-virtual {v1, p0}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    invoke-virtual {v1}, Ljava/lang/StringBuilder;->toString()Ljava/lang/String;

    move-result-object p0

    invoke-direct {v0, p0}, Ljava/io/IOException;-><init>(Ljava/lang/String;)V

    throw v0
.end method

.method static mkdirs(Ljava/io/File;)V
    .locals 3
    .annotation system Ldalvik/annotation/Throws;
        value = {
            Ljava/io/IOException;
        }
    .end annotation

    invoke-virtual {p0}, Ljava/io/File;->isDirectory()Z

    move-result v0

    if-nez v0, :cond_1

    invoke-virtual {p0}, Ljava/io/File;->mkdirs()Z

    move-result v0

    if-nez v0, :cond_1

    invoke-virtual {p0}, Ljava/io/File;->isDirectory()Z

    move-result v0

    if-eqz v0, :cond_0

    goto :goto_0

    :cond_0
    new-instance v0, Ljava/io/IOException;

    new-instance v1, Ljava/lang/StringBuilder;

    const-string v2, "cannot make "

    invoke-direct {v1, v2}, Ljava/lang/StringBuilder;-><init>(Ljava/lang/String;)V

    invoke-virtual {v1, p0}, Ljava/lang/StringBuilder;->append(Ljava/lang/Object;)Ljava/lang/StringBuilder;

    invoke-virtual {v1}, Ljava/lang/StringBuilder;->toString()Ljava/lang/String;

    move-result-object p0

    invoke-direct {v0, p0}, Ljava/io/IOException;-><init>(Ljava/lang/String;)V

    throw v0

    :cond_1
    :goto_0
    return-void
.end method

.method private static mods(Landroid/content/Context;)Ljava/io/File;
    .locals 2

    new-instance v0, Ljava/io/File;

    invoke-static {p0}, Lorg/love2d/android/PortraitExternalStorage;->saveRoot(Landroid/content/Context;)Ljava/io/File;

    move-result-object p0

    const-string v1, "ASET"

    invoke-direct {v0, p0, v1}, Ljava/io/File;-><init>(Ljava/io/File;Ljava/lang/String;)V

    return-object v0
.end method

.method public static modsFolder(Landroid/content/Context;)Ljava/io/File;
    .locals 2

    new-instance v0, Ljava/io/File;

    invoke-static {p0}, Lorg/love2d/android/PortraitExternalStorage;->mods(Landroid/content/Context;)Ljava/io/File;

    move-result-object p0

    const-string v1, "Mods"

    invoke-direct {v0, p0, v1}, Ljava/io/File;-><init>(Ljava/io/File;Ljava/lang/String;)V

    return-object v0
.end method

.method public static move(Landroid/content/Context;Z)V
    .locals 8
    .annotation system Ldalvik/annotation/Throws;
        value = {
            Ljava/io/IOException;
        }
    .end annotation

    invoke-static {p0}, Lorg/love2d/android/PortraitExternalStorage;->saves(Landroid/content/Context;)Ljava/io/File;

    move-result-object v0

    invoke-static {}, Lorg/love2d/android/PortraitExternalStorage;->sharedSaves()Ljava/io/File;

    move-result-object v1

    invoke-static {v0, v1}, Lorg/love2d/android/PortraitExternalStorage;->leadsTo(Ljava/io/File;Ljava/io/File;)Z

    move-result v2

    if-nez v2, :cond_5

    invoke-static {v0}, Lorg/love2d/android/PortraitExternalStorage;->isLink(Ljava/io/File;)Z

    move-result v2

    if-nez v2, :cond_4

    invoke-virtual {v0}, Ljava/io/File;->isDirectory()Z

    move-result v2

    if-eqz v2, :cond_4

    invoke-static {v0}, Lorg/love2d/android/PortraitExternalStorage;->lastPlayed(Ljava/io/File;)J

    move-result-wide v2

    const-wide/16 v4, 0x0

    const/4 v6, 0x0

    cmp-long v7, v2, v4

    if-lez v7, :cond_2

    invoke-static {v1}, Lorg/love2d/android/PortraitExternalStorage;->lastPlayed(Ljava/io/File;)J

    move-result-wide v2

    cmp-long v7, v2, v4

    if-lez v7, :cond_2

    if-eqz p1, :cond_0

    move-object v2, v1

    goto :goto_0

    :cond_0
    move-object v2, v0

    :goto_0
    invoke-static {p0}, Lorg/love2d/android/PortraitExternalStorage;->freshBackup(Landroid/content/Context;)Ljava/io/File;

    move-result-object v3

    invoke-static {v2, v3, v6}, Lorg/love2d/android/PortraitExternalStorage;->copyTree(Ljava/io/File;Ljava/io/File;Z)V

    if-eqz p1, :cond_1

    invoke-static {v1}, Lorg/love2d/android/PortraitExternalStorage;->deleteTree(Ljava/io/File;)V

    :cond_1
    if-eqz p1, :cond_3

    :cond_2
    invoke-static {v0, v1, v6}, Lorg/love2d/android/PortraitExternalStorage;->copyTree(Ljava/io/File;Ljava/io/File;Z)V

    :cond_3
    invoke-static {p0}, Lorg/love2d/android/PortraitExternalStorage;->kept(Landroid/content/Context;)Ljava/io/File;

    move-result-object p1

    invoke-static {p1}, Lorg/love2d/android/PortraitExternalStorage;->deleteTree(Ljava/io/File;)V

    invoke-static {p0}, Lorg/love2d/android/PortraitExternalStorage;->kept(Landroid/content/Context;)Ljava/io/File;

    move-result-object p1

    invoke-static {v0, p1}, Lorg/love2d/android/PortraitExternalStorage;->rename(Ljava/io/File;Ljava/io/File;)V

    :cond_4
    :try_start_0
    invoke-static {v0, v1}, Lorg/love2d/android/PortraitExternalStorage;->link(Ljava/io/File;Ljava/io/File;)V
    :try_end_0
    .catch Ljava/io/IOException; {:try_start_0 .. :try_end_0} :catch_0

    goto :goto_1

    :catch_0
    move-exception p1

    invoke-static {p0}, Lorg/love2d/android/PortraitExternalStorage;->restore(Landroid/content/Context;)V

    throw p1

    :cond_5
    :goto_1
    invoke-static {p0}, Lorg/love2d/android/PortraitExternalStorage;->mods(Landroid/content/Context;)Ljava/io/File;

    move-result-object p1

    invoke-static {}, Lorg/love2d/android/PortraitExternalStorage;->sharedMods()Ljava/io/File;

    move-result-object v0

    invoke-static {p1, v0}, Lorg/love2d/android/PortraitExternalStorage;->leadsTo(Ljava/io/File;Ljava/io/File;)Z

    move-result v0

    const/4 v1, 0x1

    if-nez v0, :cond_7

    invoke-static {p1}, Lorg/love2d/android/PortraitExternalStorage;->isLink(Ljava/io/File;)Z

    move-result v0

    if-nez v0, :cond_6

    invoke-virtual {p1}, Ljava/io/File;->isDirectory()Z

    move-result v0

    if-eqz v0, :cond_6

    invoke-static {}, Lorg/love2d/android/PortraitExternalStorage;->sharedMods()Ljava/io/File;

    move-result-object v0

    invoke-static {p1, v0, v1}, Lorg/love2d/android/PortraitExternalStorage;->copyTree(Ljava/io/File;Ljava/io/File;Z)V

    invoke-static {p1}, Lorg/love2d/android/PortraitExternalStorage;->deleteTree(Ljava/io/File;)V

    :cond_6
    invoke-static {}, Lorg/love2d/android/PortraitExternalStorage;->sharedMods()Ljava/io/File;

    move-result-object v0

    invoke-static {p1, v0}, Lorg/love2d/android/PortraitExternalStorage;->link(Ljava/io/File;Ljava/io/File;)V

    :cond_7
    invoke-static {p0}, Lorg/love2d/android/PortraitExternalStorage;->modsFolder(Landroid/content/Context;)Ljava/io/File;

    move-result-object p1

    invoke-static {p1}, Lorg/love2d/android/PortraitExternalStorage;->mkdirs(Ljava/io/File;)V

    invoke-static {p0}, Lorg/love2d/android/PortraitExternalStorage;->backups(Landroid/content/Context;)Ljava/io/File;

    move-result-object p1

    invoke-virtual {p1}, Ljava/io/File;->isDirectory()Z

    move-result v0

    if-eqz v0, :cond_8

    invoke-static {}, Lorg/love2d/android/PortraitExternalStorage;->sharedBackups()Ljava/io/File;

    move-result-object v0

    invoke-static {p1, v0, v1}, Lorg/love2d/android/PortraitExternalStorage;->copyTree(Ljava/io/File;Ljava/io/File;Z)V

    invoke-static {p1}, Lorg/love2d/android/PortraitExternalStorage;->deleteTree(Ljava/io/File;)V

    :cond_8
    new-instance p1, Ljava/io/File;

    invoke-virtual {p0}, Landroid/content/Context;->getFilesDir()Ljava/io/File;

    move-result-object p0

    const-string v0, "storage_private"

    invoke-direct {p1, p0, v0}, Ljava/io/File;-><init>(Ljava/io/File;Ljava/lang/String;)V

    invoke-virtual {p1}, Ljava/io/File;->delete()Z

    return-void
.end method

.method private static rename(Ljava/io/File;Ljava/io/File;)V
    .locals 2
    .annotation system Ldalvik/annotation/Throws;
        value = {
            Ljava/io/IOException;
        }
    .end annotation

    invoke-virtual {p0, p1}, Ljava/io/File;->renameTo(Ljava/io/File;)Z

    move-result p1

    if-eqz p1, :cond_0

    return-void

    :cond_0
    new-instance p1, Ljava/io/IOException;

    new-instance v0, Ljava/lang/StringBuilder;

    const-string v1, "cannot move "

    invoke-direct {v0, v1}, Ljava/lang/StringBuilder;-><init>(Ljava/lang/String;)V

    invoke-virtual {v0, p0}, Ljava/lang/StringBuilder;->append(Ljava/lang/Object;)Ljava/lang/StringBuilder;

    invoke-virtual {v0}, Ljava/lang/StringBuilder;->toString()Ljava/lang/String;

    move-result-object p0

    invoke-direct {p1, p0}, Ljava/io/IOException;-><init>(Ljava/lang/String;)V

    throw p1
.end method

.method private static restore(Landroid/content/Context;)V
    .locals 1
    .annotation system Ldalvik/annotation/Throws;
        value = {
            Ljava/io/IOException;
        }
    .end annotation

    invoke-static {p0}, Lorg/love2d/android/PortraitExternalStorage;->kept(Landroid/content/Context;)Ljava/io/File;

    move-result-object v0

    invoke-virtual {v0}, Ljava/io/File;->isDirectory()Z

    move-result v0

    if-eqz v0, :cond_0

    invoke-static {p0}, Lorg/love2d/android/PortraitExternalStorage;->saves(Landroid/content/Context;)Ljava/io/File;

    move-result-object v0

    invoke-virtual {v0}, Ljava/io/File;->exists()Z

    move-result v0

    if-nez v0, :cond_0

    invoke-static {p0}, Lorg/love2d/android/PortraitExternalStorage;->kept(Landroid/content/Context;)Ljava/io/File;

    move-result-object v0

    invoke-static {p0}, Lorg/love2d/android/PortraitExternalStorage;->saves(Landroid/content/Context;)Ljava/io/File;

    move-result-object p0

    invoke-static {v0, p0}, Lorg/love2d/android/PortraitExternalStorage;->rename(Ljava/io/File;Ljava/io/File;)V

    :cond_0
    return-void
.end method

.method public static saveRoot(Landroid/content/Context;)Ljava/io/File;
    .locals 2

    new-instance v0, Ljava/io/File;

    invoke-virtual {p0}, Landroid/content/Context;->getFilesDir()Ljava/io/File;

    move-result-object p0

    const-string v1, "save"

    invoke-direct {v0, p0, v1}, Ljava/io/File;-><init>(Ljava/io/File;Ljava/lang/String;)V

    return-object v0
.end method

.method private static saves(Landroid/content/Context;)Ljava/io/File;
    .locals 2

    new-instance v0, Ljava/io/File;

    invoke-static {p0}, Lorg/love2d/android/PortraitExternalStorage;->saveRoot(Landroid/content/Context;)Ljava/io/File;

    move-result-object p0

    const-string v1, "game"

    invoke-direct {v0, p0, v1}, Ljava/io/File;-><init>(Ljava/io/File;Ljava/lang/String;)V

    return-object v0
.end method

.method public static savesFolder(Landroid/content/Context;)Ljava/io/File;
    .locals 0

    invoke-static {p0}, Lorg/love2d/android/PortraitExternalStorage;->saves(Landroid/content/Context;)Ljava/io/File;

    move-result-object p0

    return-object p0
.end method

.method private static sharedBackups()Ljava/io/File;
    .locals 3

    new-instance v0, Ljava/io/File;

    invoke-static {}, Lorg/love2d/android/PortraitExternalStorage;->sharedRoot()Ljava/io/File;

    move-result-object v1

    const-string v2, "backups"

    invoke-direct {v0, v1, v2}, Ljava/io/File;-><init>(Ljava/io/File;Ljava/lang/String;)V

    return-object v0
.end method

.method private static sharedMods()Ljava/io/File;
    .locals 3

    new-instance v0, Ljava/io/File;

    invoke-static {}, Lorg/love2d/android/PortraitExternalStorage;->sharedRoot()Ljava/io/File;

    move-result-object v1

    const-string v2, "ASET"

    invoke-direct {v0, v1, v2}, Ljava/io/File;-><init>(Ljava/io/File;Ljava/lang/String;)V

    return-object v0
.end method

.method public static sharedRoot()Ljava/io/File;
    .locals 3

    new-instance v0, Ljava/io/File;

    invoke-static {}, Landroid/os/Environment;->getExternalStorageDirectory()Ljava/io/File;

    move-result-object v1

    const-string v2, "Documents/Balatro"

    invoke-direct {v0, v1, v2}, Ljava/io/File;-><init>(Ljava/io/File;Ljava/lang/String;)V

    return-object v0
.end method

.method private static sharedSaves()Ljava/io/File;
    .locals 3

    new-instance v0, Ljava/io/File;

    invoke-static {}, Lorg/love2d/android/PortraitExternalStorage;->sharedRoot()Ljava/io/File;

    move-result-object v1

    const-string v2, "game/save"

    invoke-direct {v0, v1, v2}, Ljava/io/File;-><init>(Ljava/io/File;Ljava/lang/String;)V

    return-object v0
.end method

.method public static state(Landroid/content/Context;)I
    .locals 4

    invoke-static {}, Lorg/love2d/android/PortraitExternalStorage;->isSupported()Z

    move-result v0

    const/4 v1, 0x0

    if-nez v0, :cond_0

    return v1

    :cond_0
    invoke-static {p0}, Lorg/love2d/android/PortraitExternalStorage;->saves(Landroid/content/Context;)Ljava/io/File;

    move-result-object v0

    invoke-static {v0}, Lorg/love2d/android/PortraitExternalStorage;->isLink(Ljava/io/File;)Z

    move-result v0

    const/4 v2, 0x1

    if-nez v0, :cond_2

    invoke-static {p0}, Lorg/love2d/android/PortraitExternalStorage;->mods(Landroid/content/Context;)Ljava/io/File;

    move-result-object v0

    invoke-static {v0}, Lorg/love2d/android/PortraitExternalStorage;->isLink(Ljava/io/File;)Z

    move-result v0

    if-eqz v0, :cond_1

    goto :goto_0

    :cond_1
    const/4 v0, 0x0

    goto :goto_1

    :cond_2
    :goto_0
    const/4 v0, 0x1

    :goto_1
    invoke-static {}, Lorg/love2d/android/PortraitExternalStorage;->hasAccess()Z

    move-result v3

    if-nez v3, :cond_4

    if-eqz v0, :cond_3

    const/4 p0, 0x2

    return p0

    :cond_3
    new-instance v0, Ljava/io/File;

    invoke-virtual {p0}, Landroid/content/Context;->getFilesDir()Ljava/io/File;

    move-result-object p0

    const-string v1, "storage_private"

    invoke-direct {v0, p0, v1}, Ljava/io/File;-><init>(Ljava/io/File;Ljava/lang/String;)V

    invoke-virtual {v0}, Ljava/io/File;->exists()Z

    move-result p0

    xor-int/2addr p0, v2

    return p0

    :cond_4
    invoke-static {p0}, Lorg/love2d/android/PortraitExternalStorage;->saves(Landroid/content/Context;)Ljava/io/File;

    move-result-object v0

    invoke-static {}, Lorg/love2d/android/PortraitExternalStorage;->sharedSaves()Ljava/io/File;

    move-result-object v2

    invoke-static {v0, v2}, Lorg/love2d/android/PortraitExternalStorage;->leadsTo(Ljava/io/File;Ljava/io/File;)Z

    move-result v0

    if-eqz v0, :cond_5

    invoke-static {p0}, Lorg/love2d/android/PortraitExternalStorage;->mods(Landroid/content/Context;)Ljava/io/File;

    move-result-object v0

    invoke-static {}, Lorg/love2d/android/PortraitExternalStorage;->sharedMods()Ljava/io/File;

    move-result-object v2

    invoke-static {v0, v2}, Lorg/love2d/android/PortraitExternalStorage;->leadsTo(Ljava/io/File;Ljava/io/File;)Z

    move-result v0

    if-eqz v0, :cond_5

    return v1

    :cond_5
    invoke-static {p0}, Lorg/love2d/android/PortraitExternalStorage;->saves(Landroid/content/Context;)Ljava/io/File;

    move-result-object v0

    invoke-static {v0}, Lorg/love2d/android/PortraitExternalStorage;->isLink(Ljava/io/File;)Z

    move-result v0

    if-nez v0, :cond_6

    invoke-static {p0}, Lorg/love2d/android/PortraitExternalStorage;->saves(Landroid/content/Context;)Ljava/io/File;

    move-result-object p0

    invoke-static {p0}, Lorg/love2d/android/PortraitExternalStorage;->lastPlayed(Ljava/io/File;)J

    move-result-wide v0

    const-wide/16 v2, 0x0

    cmp-long p0, v0, v2

    if-lez p0, :cond_6

    invoke-static {}, Lorg/love2d/android/PortraitExternalStorage;->sharedSaves()Ljava/io/File;

    move-result-object p0

    invoke-static {p0}, Lorg/love2d/android/PortraitExternalStorage;->lastPlayed(Ljava/io/File;)J

    move-result-wide v0

    cmp-long p0, v0, v2

    if-lez p0, :cond_6

    const/4 p0, 0x4

    return p0

    :cond_6
    const/4 p0, 0x3

    return p0
.end method

.method public static stayPrivate(Landroid/content/Context;)V
    .locals 2
    .annotation system Ldalvik/annotation/Throws;
        value = {
            Ljava/io/IOException;
        }
    .end annotation

    invoke-static {p0}, Lorg/love2d/android/PortraitExternalStorage;->saves(Landroid/content/Context;)Ljava/io/File;

    move-result-object v0

    invoke-static {v0}, Lorg/love2d/android/PortraitExternalStorage;->unlink(Ljava/io/File;)V

    invoke-static {p0}, Lorg/love2d/android/PortraitExternalStorage;->restore(Landroid/content/Context;)V

    invoke-static {p0}, Lorg/love2d/android/PortraitExternalStorage;->mods(Landroid/content/Context;)Ljava/io/File;

    move-result-object v0

    invoke-static {v0}, Lorg/love2d/android/PortraitExternalStorage;->unlink(Ljava/io/File;)V

    invoke-static {p0}, Lorg/love2d/android/PortraitExternalStorage;->modsFolder(Landroid/content/Context;)Ljava/io/File;

    move-result-object v0

    invoke-static {v0}, Lorg/love2d/android/PortraitExternalStorage;->mkdirs(Ljava/io/File;)V

    new-instance v0, Ljava/io/File;

    invoke-virtual {p0}, Landroid/content/Context;->getFilesDir()Ljava/io/File;

    move-result-object p0

    const-string v1, "storage_private"

    invoke-direct {v0, p0, v1}, Ljava/io/File;-><init>(Ljava/io/File;Ljava/lang/String;)V

    invoke-virtual {v0}, Ljava/io/File;->createNewFile()Z

    return-void
.end method

.method private static unlink(Ljava/io/File;)V
    .locals 3
    .annotation system Ldalvik/annotation/Throws;
        value = {
            Ljava/io/IOException;
        }
    .end annotation

    invoke-static {p0}, Lorg/love2d/android/PortraitExternalStorage;->isLink(Ljava/io/File;)Z

    move-result v0

    if-nez v0, :cond_0

    goto :goto_0

    :cond_0
    invoke-virtual {p0}, Ljava/io/File;->delete()Z

    move-result v0

    if-eqz v0, :cond_1

    :goto_0
    return-void

    :cond_1
    new-instance v0, Ljava/io/IOException;

    new-instance v1, Ljava/lang/StringBuilder;

    const-string v2, "cannot remove "

    invoke-direct {v1, v2}, Ljava/lang/StringBuilder;-><init>(Ljava/lang/String;)V

    invoke-virtual {v1, p0}, Ljava/lang/StringBuilder;->append(Ljava/lang/Object;)Ljava/lang/StringBuilder;

    invoke-virtual {v1}, Ljava/lang/StringBuilder;->toString()Ljava/lang/String;

    move-result-object p0

    invoke-direct {v0, p0}, Ljava/io/IOException;-><init>(Ljava/lang/String;)V

    throw v0
.end method

.method static warn(Ljava/lang/String;Ljava/lang/Throwable;)V
    .locals 1

    const-string v0, "BalatroPortrait"

    invoke-static {v0, p0, p1}, Landroid/util/Log;->w(Ljava/lang/String;Ljava/lang/String;Ljava/lang/Throwable;)I

    return-void
.end method
