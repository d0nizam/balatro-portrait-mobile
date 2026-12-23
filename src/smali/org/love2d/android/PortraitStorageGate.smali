.class public Lorg/love2d/android/PortraitStorageGate;
.super Landroid/app/Activity;

# annotations
.annotation system Ldalvik/annotation/MemberClasses;
    value = {
        Lorg/love2d/android/PortraitStorageGate$Choice;
    }
.end annotation

# static fields
.field private static final ALLOW:I = 0x0

.field static final ALLOW_FILES:Ljava/lang/String; = "allow_files"

.field private static final KEEP_DOCUMENTS:I = 0x3

.field private static final KEEP_PHONE:I = 0x2

.field static final LAUNCHER:Ljava/lang/String; = "portrait_launcher"

.field private static final PLAY_PRIVATE:I = 0x1

# instance fields
.field private final handler:Landroid/os/Handler;

.field private inSettings:Z

.field private left:Z

.field private started:Z

.field private toSettings:Z

# direct methods
.method public constructor <init>()V
    .locals 2

    invoke-direct {p0}, Landroid/app/Activity;-><init>()V

    new-instance v0, Landroid/os/Handler;

    invoke-static {}, Landroid/os/Looper;->getMainLooper()Landroid/os/Looper;

    move-result-object v1

    invoke-direct {v0, v1}, Landroid/os/Handler;-><init>(Landroid/os/Looper;)V

    iput-object v0, p0, Lorg/love2d/android/PortraitStorageGate;->handler:Landroid/os/Handler;

    return-void
.end method

.method static synthetic access$000(Lorg/love2d/android/PortraitStorageGate;)V
    .locals 0

    invoke-direct {p0}, Lorg/love2d/android/PortraitStorageGate;->openSettings()V

    return-void
.end method

.method static synthetic access$100(Lorg/love2d/android/PortraitStorageGate;)V
    .locals 0

    invoke-direct {p0}, Lorg/love2d/android/PortraitStorageGate;->stayPrivate()V

    return-void
.end method

.method static synthetic access$200(Lorg/love2d/android/PortraitStorageGate;Z)V
    .locals 0

    invoke-direct {p0, p1}, Lorg/love2d/android/PortraitStorageGate;->move(Z)V

    return-void
.end method

.method static synthetic access$300(Lorg/love2d/android/PortraitStorageGate;Ljava/lang/Exception;)V
    .locals 0

    invoke-direct {p0, p1}, Lorg/love2d/android/PortraitStorageGate;->failed(Ljava/lang/Exception;)V

    return-void
.end method

.method static synthetic access$400(Lorg/love2d/android/PortraitStorageGate;)V
    .locals 0

    invoke-direct {p0}, Lorg/love2d/android/PortraitStorageGate;->open()V

    return-void
.end method

.method static synthetic access$500(Lorg/love2d/android/PortraitStorageGate;)Landroid/os/Handler;
    .locals 0

    iget-object p0, p0, Lorg/love2d/android/PortraitStorageGate;->handler:Landroid/os/Handler;

    return-object p0
.end method

.method private ask(Lorg/love2d/android/PortraitText;Ljava/lang/String;Lorg/love2d/android/PortraitText;ILorg/love2d/android/PortraitText;I)V
    .locals 3

    new-instance v0, Landroid/app/AlertDialog$Builder;

    const v1, 0x1030226

    invoke-direct {v0, p0, v1}, Landroid/app/AlertDialog$Builder;-><init>(Landroid/content/Context;I)V

    const/4 v1, 0x0

    new-array v2, v1, [Ljava/lang/Object;

    invoke-virtual {p1, v2}, Lorg/love2d/android/PortraitText;->get([Ljava/lang/Object;)Ljava/lang/String;

    move-result-object p1

    invoke-virtual {v0, p1}, Landroid/app/AlertDialog$Builder;->setTitle(Ljava/lang/CharSequence;)Landroid/app/AlertDialog$Builder;

    move-result-object p1

    invoke-virtual {p1, p2}, Landroid/app/AlertDialog$Builder;->setMessage(Ljava/lang/CharSequence;)Landroid/app/AlertDialog$Builder;

    move-result-object p1

    invoke-virtual {p1, v1}, Landroid/app/AlertDialog$Builder;->setCancelable(Z)Landroid/app/AlertDialog$Builder;

    move-result-object p1

    new-array p2, v1, [Ljava/lang/Object;

    invoke-virtual {p3, p2}, Lorg/love2d/android/PortraitText;->get([Ljava/lang/Object;)Ljava/lang/String;

    move-result-object p2

    new-instance p3, Lorg/love2d/android/PortraitStorageGate$Choice;

    invoke-direct {p3, p0, p4}, Lorg/love2d/android/PortraitStorageGate$Choice;-><init>(Lorg/love2d/android/PortraitStorageGate;I)V

    invoke-virtual {p1, p2, p3}, Landroid/app/AlertDialog$Builder;->setPositiveButton(Ljava/lang/CharSequence;Landroid/content/DialogInterface$OnClickListener;)Landroid/app/AlertDialog$Builder;

    move-result-object p1

    new-array p2, v1, [Ljava/lang/Object;

    invoke-virtual {p5, p2}, Lorg/love2d/android/PortraitText;->get([Ljava/lang/Object;)Ljava/lang/String;

    move-result-object p2

    new-instance p3, Lorg/love2d/android/PortraitStorageGate$Choice;

    invoke-direct {p3, p0, p6}, Lorg/love2d/android/PortraitStorageGate$Choice;-><init>(Lorg/love2d/android/PortraitStorageGate;I)V

    invoke-virtual {p1, p2, p3}, Landroid/app/AlertDialog$Builder;->setNegativeButton(Ljava/lang/CharSequence;Landroid/content/DialogInterface$OnClickListener;)Landroid/app/AlertDialog$Builder;

    move-result-object p1

    invoke-virtual {p1}, Landroid/app/AlertDialog$Builder;->show()Landroid/app/AlertDialog;

    return-void
.end method

.method private failed(Ljava/lang/Exception;)V
    .locals 4

    const-string v0, "storage"

    invoke-static {v0, p1}, Lorg/love2d/android/PortraitExternalStorage;->warn(Ljava/lang/String;Ljava/lang/Throwable;)V

    sget-object v0, Lorg/love2d/android/PortraitText;->MOVE_FAILED:Lorg/love2d/android/PortraitText;

    invoke-virtual {p1}, Ljava/lang/Exception;->getMessage()Ljava/lang/String;

    move-result-object p1

    const/4 v1, 0x1

    new-array v2, v1, [Ljava/lang/Object;

    const/4 v3, 0x0

    aput-object p1, v2, v3

    invoke-virtual {v0, v2}, Lorg/love2d/android/PortraitText;->get([Ljava/lang/Object;)Ljava/lang/String;

    move-result-object p1

    invoke-static {p0, p1, v1}, Landroid/widget/Toast;->makeText(Landroid/content/Context;Ljava/lang/CharSequence;I)Landroid/widget/Toast;

    move-result-object p1

    invoke-virtual {p1}, Landroid/widget/Toast;->show()V

    return-void
.end method

.method private move(Z)V
    .locals 3

    sget-object v0, Lorg/love2d/android/PortraitText;->MOVING:Lorg/love2d/android/PortraitText;

    const/4 v1, 0x0

    new-array v2, v1, [Ljava/lang/Object;

    invoke-virtual {v0, v2}, Lorg/love2d/android/PortraitText;->get([Ljava/lang/Object;)Ljava/lang/String;

    move-result-object v0

    invoke-static {p0, v0, v1}, Landroid/widget/Toast;->makeText(Landroid/content/Context;Ljava/lang/CharSequence;I)Landroid/widget/Toast;

    move-result-object v0

    invoke-virtual {v0}, Landroid/widget/Toast;->show()V

    new-instance v0, Ljava/lang/Thread;

    new-instance v1, Lorg/love2d/android/PortraitStorageGate$1;

    invoke-direct {v1, p0, p1}, Lorg/love2d/android/PortraitStorageGate$1;-><init>(Lorg/love2d/android/PortraitStorageGate;Z)V

    invoke-direct {v0, v1}, Ljava/lang/Thread;-><init>(Ljava/lang/Runnable;)V

    invoke-virtual {v0}, Ljava/lang/Thread;->start()V

    return-void
.end method

.method private next()V
    .locals 9

    invoke-static {p0}, Lorg/love2d/android/PortraitExternalStorage;->state(Landroid/content/Context;)I

    move-result v1

    if-nez v1, :cond_0

    invoke-direct {p0}, Lorg/love2d/android/PortraitStorageGate;->open()V

    return-void

    :cond_0
    const/4 v2, 0x0

    const/4 v3, 0x1

    if-ne v1, v3, :cond_2

    sget-object v1, Lorg/love2d/android/PortraitText;->STORAGE_TITLE:Lorg/love2d/android/PortraitText;

    new-instance v4, Ljava/lang/StringBuilder;

    invoke-direct {v4}, Ljava/lang/StringBuilder;-><init>()V

    sget-object v5, Lorg/love2d/android/PortraitText;->STORAGE_ASK:Lorg/love2d/android/PortraitText;

    new-array v6, v2, [Ljava/lang/Object;

    invoke-virtual {v5, v6}, Lorg/love2d/android/PortraitText;->get([Ljava/lang/Object;)Ljava/lang/String;

    move-result-object v5

    invoke-virtual {v4, v5}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    invoke-static {p0, v3}, Lorg/love2d/android/PortraitLauncher;->wanted(Landroid/content/Context;Z)Z

    move-result v3

    if-eqz v3, :cond_1

    new-instance v3, Ljava/lang/StringBuilder;

    const-string v5, "\n\n"

    invoke-direct {v3, v5}, Ljava/lang/StringBuilder;-><init>(Ljava/lang/String;)V

    sget-object v5, Lorg/love2d/android/PortraitText;->STORAGE_FINDS:Lorg/love2d/android/PortraitText;

    new-array v2, v2, [Ljava/lang/Object;

    invoke-virtual {v5, v2}, Lorg/love2d/android/PortraitText;->get([Ljava/lang/Object;)Ljava/lang/String;

    move-result-object v2

    invoke-virtual {v3, v2}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    invoke-virtual {v3}, Ljava/lang/StringBuilder;->toString()Ljava/lang/String;

    move-result-object v2

    goto :goto_0

    :cond_1
    const-string v2, ""

    :goto_0
    invoke-virtual {v4, v2}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    invoke-virtual {v4}, Ljava/lang/StringBuilder;->toString()Ljava/lang/String;

    move-result-object v2

    :goto_1
    sget-object v3, Lorg/love2d/android/PortraitText;->ALLOW:Lorg/love2d/android/PortraitText;

    sget-object v5, Lorg/love2d/android/PortraitText;->PLAY_WITHOUT:Lorg/love2d/android/PortraitText;

    const/4 v6, 0x1

    const/4 v4, 0x0

    :goto_2
    move-object v0, p0

    invoke-direct/range {v0 .. v6}, Lorg/love2d/android/PortraitStorageGate;->ask(Lorg/love2d/android/PortraitText;Ljava/lang/String;Lorg/love2d/android/PortraitText;ILorg/love2d/android/PortraitText;I)V

    return-void

    :cond_2
    const/4 v0, 0x2

    if-ne v1, v0, :cond_3

    sget-object v1, Lorg/love2d/android/PortraitText;->LOST_TITLE:Lorg/love2d/android/PortraitText;

    sget-object v0, Lorg/love2d/android/PortraitText;->LOST:Lorg/love2d/android/PortraitText;

    new-array v2, v2, [Ljava/lang/Object;

    invoke-virtual {v0, v2}, Lorg/love2d/android/PortraitText;->get([Ljava/lang/Object;)Ljava/lang/String;

    move-result-object v2

    goto :goto_1

    :cond_3
    const/4 v5, 0x4

    if-ne v1, v5, :cond_4

    sget-object v1, Lorg/love2d/android/PortraitText;->TWO_SAVES_TITLE:Lorg/love2d/android/PortraitText;

    sget-object v5, Lorg/love2d/android/PortraitText;->TWO_SAVES:Lorg/love2d/android/PortraitText;

    invoke-static {}, Lorg/love2d/android/PortraitExternalStorage;->lastPlayedInDocuments()J

    move-result-wide v6

    invoke-direct {p0, v6, v7}, Lorg/love2d/android/PortraitStorageGate;->when(J)Ljava/lang/CharSequence;

    move-result-object v6

    invoke-static {p0}, Lorg/love2d/android/PortraitExternalStorage;->lastPlayedHere(Landroid/content/Context;)J

    move-result-wide v7

    invoke-direct {p0, v7, v8}, Lorg/love2d/android/PortraitStorageGate;->when(J)Ljava/lang/CharSequence;

    move-result-object v7

    new-array v0, v0, [Ljava/lang/Object;

    aput-object v6, v0, v2

    aput-object v7, v0, v3

    invoke-virtual {v5, v0}, Lorg/love2d/android/PortraitText;->get([Ljava/lang/Object;)Ljava/lang/String;

    move-result-object v2

    sget-object v3, Lorg/love2d/android/PortraitText;->KEEP_DOCUMENTS:Lorg/love2d/android/PortraitText;

    sget-object v5, Lorg/love2d/android/PortraitText;->KEEP_PHONE:Lorg/love2d/android/PortraitText;

    const/4 v6, 0x2

    const/4 v4, 0x3

    goto :goto_2

    :cond_4
    invoke-direct {p0, v3}, Lorg/love2d/android/PortraitStorageGate;->move(Z)V

    return-void
.end method

.method private open()V
    .locals 5

    iget-boolean v0, p0, Lorg/love2d/android/PortraitStorageGate;->started:Z

    if-eqz v0, :cond_0

    return-void

    :cond_0
    const/4 v0, 0x1

    iput-boolean v0, p0, Lorg/love2d/android/PortraitStorageGate;->started:Z

    iget-boolean v1, p0, Lorg/love2d/android/PortraitStorageGate;->left:Z

    const/4 v2, 0x0

    if-nez v1, :cond_2

    invoke-static {p0}, Lorg/love2d/android/PortraitExternalStorage;->inDocuments(Landroid/content/Context;)Z

    move-result v1

    if-nez v1, :cond_1

    goto :goto_0

    :cond_1
    const/4 v0, 0x0

    :cond_2
    :goto_0
    invoke-direct {p0, v0}, Lorg/love2d/android/PortraitStorageGate;->showOwnFolder(Z)V

    invoke-virtual {p0}, Lorg/love2d/android/PortraitStorageGate;->getIntent()Landroid/content/Intent;

    move-result-object v0

    const-string v1, "portrait_launcher"

    invoke-virtual {v0, v1, v2}, Landroid/content/Intent;->getBooleanExtra(Ljava/lang/String;Z)Z

    move-result v0

    invoke-static {p0, v0}, Lorg/love2d/android/PortraitLauncher;->wanted(Landroid/content/Context;Z)Z

    move-result v2

    if-eqz v2, :cond_3

    const-string v2, "PortraitLauncher"

    goto :goto_1

    :cond_3
    const-string v2, "GameActivity"

    :goto_1
    new-instance v3, Landroid/content/Intent;

    invoke-direct {v3}, Landroid/content/Intent;-><init>()V

    const-string v4, "org.love2d.android."

    invoke-virtual {v4, v2}, Ljava/lang/String;->concat(Ljava/lang/String;)Ljava/lang/String;

    move-result-object v2

    invoke-virtual {v3, p0, v2}, Landroid/content/Intent;->setClassName(Landroid/content/Context;Ljava/lang/String;)Landroid/content/Intent;

    move-result-object v2

    invoke-virtual {v2, v1, v0}, Landroid/content/Intent;->putExtra(Ljava/lang/String;Z)Landroid/content/Intent;

    move-result-object v0

    invoke-virtual {p0, v0}, Lorg/love2d/android/PortraitStorageGate;->startActivity(Landroid/content/Intent;)V

    invoke-virtual {p0}, Lorg/love2d/android/PortraitStorageGate;->finish()V

    return-void
.end method

.method private openSettings()V
    .locals 4

    const-string v0, "package:"

    const/4 v1, 0x1

    iput-boolean v1, p0, Lorg/love2d/android/PortraitStorageGate;->inSettings:Z

    :try_start_0
    new-instance v1, Landroid/content/Intent;

    const-string v2, "android.settings.MANAGE_APP_ALL_FILES_ACCESS_PERMISSION"

    new-instance v3, Ljava/lang/StringBuilder;

    invoke-direct {v3, v0}, Ljava/lang/StringBuilder;-><init>(Ljava/lang/String;)V

    invoke-virtual {p0}, Lorg/love2d/android/PortraitStorageGate;->getPackageName()Ljava/lang/String;

    move-result-object v0

    invoke-virtual {v3, v0}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    invoke-virtual {v3}, Ljava/lang/StringBuilder;->toString()Ljava/lang/String;

    move-result-object v0

    invoke-static {v0}, Landroid/net/Uri;->parse(Ljava/lang/String;)Landroid/net/Uri;

    move-result-object v0

    invoke-direct {v1, v2, v0}, Landroid/content/Intent;-><init>(Ljava/lang/String;Landroid/net/Uri;)V

    invoke-virtual {p0, v1}, Lorg/love2d/android/PortraitStorageGate;->startActivity(Landroid/content/Intent;)V
    :try_end_0
    .catch Ljava/lang/RuntimeException; {:try_start_0 .. :try_end_0} :catch_0

    return-void

    :catch_0
    :try_start_1
    new-instance v0, Landroid/content/Intent;

    const-string v1, "android.settings.MANAGE_ALL_FILES_ACCESS_PERMISSION"

    invoke-direct {v0, v1}, Landroid/content/Intent;-><init>(Ljava/lang/String;)V

    invoke-virtual {p0, v0}, Lorg/love2d/android/PortraitStorageGate;->startActivity(Landroid/content/Intent;)V
    :try_end_1
    .catch Ljava/lang/RuntimeException; {:try_start_1 .. :try_end_1} :catch_1

    goto :goto_0

    :catch_1
    const/4 v0, 0x0

    iput-boolean v0, p0, Lorg/love2d/android/PortraitStorageGate;->inSettings:Z

    invoke-direct {p0}, Lorg/love2d/android/PortraitStorageGate;->stayPrivate()V

    :goto_0
    return-void
.end method

.method private showOwnFolder(Z)V
    .locals 3

    :try_start_0
    invoke-virtual {p0}, Lorg/love2d/android/PortraitStorageGate;->getPackageManager()Landroid/content/pm/PackageManager;

    move-result-object v0

    new-instance v1, Landroid/content/ComponentName;

    const-string v2, "org.love2d.android.LoveDocumentsProvider"

    invoke-direct {v1, p0, v2}, Landroid/content/ComponentName;-><init>(Landroid/content/Context;Ljava/lang/String;)V

    if-eqz p1, :cond_0

    const/4 p1, 0x0

    goto :goto_0

    :cond_0
    const/4 p1, 0x2

    :goto_0
    const/4 v2, 0x1

    invoke-virtual {v0, v1, p1, v2}, Landroid/content/pm/PackageManager;->setComponentEnabledSetting(Landroid/content/ComponentName;II)V
    :try_end_0
    .catch Ljava/lang/RuntimeException; {:try_start_0 .. :try_end_0} :catch_0

    return-void

    :catch_0
    move-exception p1

    const-string v0, "storage"

    invoke-static {v0, p1}, Lorg/love2d/android/PortraitExternalStorage;->warn(Ljava/lang/String;Ljava/lang/Throwable;)V

    return-void
.end method

.method private stayPrivate()V
    .locals 1

    :try_start_0
    invoke-static {p0}, Lorg/love2d/android/PortraitExternalStorage;->stayPrivate(Landroid/content/Context;)V
    :try_end_0
    .catch Ljava/lang/Exception; {:try_start_0 .. :try_end_0} :catch_0

    goto :goto_0

    :catch_0
    move-exception v0

    invoke-direct {p0, v0}, Lorg/love2d/android/PortraitStorageGate;->failed(Ljava/lang/Exception;)V

    :goto_0
    invoke-direct {p0}, Lorg/love2d/android/PortraitStorageGate;->open()V

    return-void
.end method

.method private when(J)Ljava/lang/CharSequence;
    .locals 1

    const/16 v0, 0x15

    invoke-static {p0, p1, p2, v0}, Landroid/text/format/DateUtils;->formatDateTime(Landroid/content/Context;JI)Ljava/lang/String;

    move-result-object p1

    return-object p1
.end method

# virtual methods
.method protected onCreate(Landroid/os/Bundle;)V
    .locals 3

    invoke-super {p0, p1}, Landroid/app/Activity;->onCreate(Landroid/os/Bundle;)V

    const/4 v0, 0x1

    :try_start_0
    invoke-static {p0}, Lorg/love2d/android/PortraitExternalStorage;->adopt(Landroid/content/Context;)V
    :try_end_0
    .catch Ljava/io/IOException; {:try_start_0 .. :try_end_0} :catch_0

    goto :goto_0

    :catch_0
    move-exception v1

    iput-boolean v0, p0, Lorg/love2d/android/PortraitStorageGate;->left:Z

    invoke-direct {p0, v1}, Lorg/love2d/android/PortraitStorageGate;->failed(Ljava/lang/Exception;)V

    :goto_0
    const/4 v1, 0x0

    if-nez p1, :cond_0

    invoke-virtual {p0}, Lorg/love2d/android/PortraitStorageGate;->getIntent()Landroid/content/Intent;

    move-result-object p1

    const-string v2, "allow_files"

    invoke-virtual {p1, v2, v1}, Landroid/content/Intent;->getBooleanExtra(Ljava/lang/String;Z)Z

    move-result p1

    if-eqz p1, :cond_0

    goto :goto_1

    :cond_0
    const/4 v0, 0x0

    :goto_1
    iput-boolean v0, p0, Lorg/love2d/android/PortraitStorageGate;->toSettings:Z

    if-nez v0, :cond_1

    invoke-direct {p0}, Lorg/love2d/android/PortraitStorageGate;->next()V

    :cond_1
    return-void
.end method

.method protected onResume()V
    .locals 2

    invoke-super {p0}, Landroid/app/Activity;->onResume()V

    iget-boolean v0, p0, Lorg/love2d/android/PortraitStorageGate;->toSettings:Z

    const/4 v1, 0x0

    if-eqz v0, :cond_0

    iput-boolean v1, p0, Lorg/love2d/android/PortraitStorageGate;->toSettings:Z

    invoke-direct {p0}, Lorg/love2d/android/PortraitStorageGate;->openSettings()V

    return-void

    :cond_0
    iget-boolean v0, p0, Lorg/love2d/android/PortraitStorageGate;->inSettings:Z

    if-nez v0, :cond_1

    return-void

    :cond_1
    iput-boolean v1, p0, Lorg/love2d/android/PortraitStorageGate;->inSettings:Z

    invoke-direct {p0}, Lorg/love2d/android/PortraitStorageGate;->next()V

    return-void
.end method
