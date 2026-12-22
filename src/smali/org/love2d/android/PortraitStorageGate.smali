.class public Lorg/love2d/android/PortraitStorageGate;
.super Landroid/app/Activity;
.source "PortraitStorageGate.java"

# interfaces
.implements Ljava/lang/Runnable;


# static fields
.field private static final TAG:Ljava/lang/String; = "BalatroPortrait"


# instance fields
.field private handler:Landroid/os/Handler;

.field private launched:Z

.field private paused:Z

.field private resumed:Z

.field private volatile working:Z


# direct methods
.method public constructor <init>()V
    .locals 0

    invoke-direct {p0}, Landroid/app/Activity;-><init>()V

    return-void
.end method

.method private begin()V
    .locals 2

    iget-boolean v0, p0, Lorg/love2d/android/PortraitStorageGate;->working:Z

    if-nez v0, :cond_1

    iget-boolean v0, p0, Lorg/love2d/android/PortraitStorageGate;->launched:Z

    if-eqz v0, :cond_0

    goto :goto_0

    :cond_0
    const/4 v0, 0x1

    iput-boolean v0, p0, Lorg/love2d/android/PortraitStorageGate;->working:Z

    const-string v0, "Preparing saves and mods..."

    const/4 v1, 0x0

    invoke-static {p0, v0, v1}, Landroid/widget/Toast;->makeText(Landroid/content/Context;Ljava/lang/CharSequence;I)Landroid/widget/Toast;

    move-result-object v0

    invoke-virtual {v0}, Landroid/widget/Toast;->show()V

    new-instance v0, Ljava/lang/Thread;

    invoke-direct {v0, p0}, Ljava/lang/Thread;-><init>(Ljava/lang/Runnable;)V

    invoke-virtual {v0}, Ljava/lang/Thread;->start()V

    return-void

    :cond_1
    :goto_0
    return-void
.end method

.method private launch()V
    .locals 3

    iget-boolean v0, p0, Lorg/love2d/android/PortraitStorageGate;->launched:Z

    if-eqz v0, :cond_0

    return-void

    :cond_0
    const/4 v0, 0x1

    iput-boolean v0, p0, Lorg/love2d/android/PortraitStorageGate;->launched:Z

    :try_start_0
    new-instance v0, Landroid/content/Intent;

    invoke-direct {v0}, Landroid/content/Intent;-><init>()V

    const-string v1, "org.love2d.android.GameActivity"

    invoke-virtual {v0, p0, v1}, Landroid/content/Intent;->setClassName(Landroid/content/Context;Ljava/lang/String;)Landroid/content/Intent;

    move-result-object v0

    invoke-virtual {p0, v0}, Lorg/love2d/android/PortraitStorageGate;->startActivity(Landroid/content/Intent;)V
    :try_end_0
    .catchall {:try_start_0 .. :try_end_0} :catchall_0

    goto :goto_0

    :catchall_0
    move-exception v0

    :try_start_1
    const-string v1, "BalatroPortrait"

    const-string v2, "could not start game"

    invoke-static {v1, v2, v0}, Landroid/util/Log;->w(Ljava/lang/String;Ljava/lang/String;Ljava/lang/Throwable;)I
    :try_end_1
    .catchall {:try_start_1 .. :try_end_1} :catchall_1

    :goto_0
    invoke-virtual {p0}, Lorg/love2d/android/PortraitStorageGate;->finish()V

    nop

    return-void

    :catchall_1
    move-exception v0

    invoke-virtual {p0}, Lorg/love2d/android/PortraitStorageGate;->finish()V

    throw v0
.end method

.method private openSettings()V
    .locals 4

    const-string v0, "Allow all files access so saves and mods can be stored in Documents/Balatro"

    const/4 v1, 0x1

    invoke-static {p0, v0, v1}, Landroid/widget/Toast;->makeText(Landroid/content/Context;Ljava/lang/CharSequence;I)Landroid/widget/Toast;

    move-result-object v0

    invoke-virtual {v0}, Landroid/widget/Toast;->show()V

    :try_start_0
    new-instance v0, Landroid/content/Intent;

    const-string v2, "android.settings.MANAGE_APP_ALL_FILES_ACCESS_PERMISSION"

    invoke-direct {v0, v2}, Landroid/content/Intent;-><init>(Ljava/lang/String;)V

    new-instance v2, Ljava/lang/StringBuilder;

    invoke-direct {v2}, Ljava/lang/StringBuilder;-><init>()V

    const-string v3, "package:"

    invoke-virtual {v2, v3}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object v2

    invoke-virtual {p0}, Lorg/love2d/android/PortraitStorageGate;->getPackageName()Ljava/lang/String;

    move-result-object v3

    invoke-virtual {v2, v3}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object v2

    invoke-virtual {v2}, Ljava/lang/StringBuilder;->toString()Ljava/lang/String;

    move-result-object v2

    invoke-static {v2}, Landroid/net/Uri;->parse(Ljava/lang/String;)Landroid/net/Uri;

    move-result-object v2

    invoke-virtual {v0, v2}, Landroid/content/Intent;->setData(Landroid/net/Uri;)Landroid/content/Intent;

    invoke-virtual {p0, v0}, Lorg/love2d/android/PortraitStorageGate;->startActivity(Landroid/content/Intent;)V
    :try_end_0
    .catchall {:try_start_0 .. :try_end_0} :catchall_0

    return-void

    :catchall_0
    move-exception v0

    :try_start_1
    new-instance v0, Landroid/content/Intent;

    const-string v2, "android.settings.MANAGE_ALL_FILES_ACCESS_PERMISSION"

    invoke-direct {v0, v2}, Landroid/content/Intent;-><init>(Ljava/lang/String;)V

    invoke-virtual {p0, v0}, Lorg/love2d/android/PortraitStorageGate;->startActivity(Landroid/content/Intent;)V
    :try_end_1
    .catchall {:try_start_1 .. :try_end_1} :catchall_1

    goto :goto_0

    :catchall_1
    move-exception v0

    const-string v0, "Open Settings > Apps > Balatro > Permissions and allow all files access"

    invoke-static {p0, v0, v1}, Landroid/widget/Toast;->makeText(Landroid/content/Context;Ljava/lang/CharSequence;I)Landroid/widget/Toast;

    move-result-object v0

    invoke-virtual {v0}, Landroid/widget/Toast;->show()V

    invoke-virtual {p0}, Lorg/love2d/android/PortraitStorageGate;->finish()V

    :goto_0
    return-void
.end method


# virtual methods
.method protected onCreate(Landroid/os/Bundle;)V
    .locals 1

    invoke-super {p0, p1}, Landroid/app/Activity;->onCreate(Landroid/os/Bundle;)V

    new-instance p1, Landroid/os/Handler;

    invoke-static {}, Landroid/os/Looper;->getMainLooper()Landroid/os/Looper;

    move-result-object v0

    invoke-direct {p1, v0}, Landroid/os/Handler;-><init>(Landroid/os/Looper;)V

    iput-object p1, p0, Lorg/love2d/android/PortraitStorageGate;->handler:Landroid/os/Handler;

    invoke-static {p0}, Lorg/love2d/android/PortraitExternalStorage;->isReady(Landroid/content/Context;)Z

    move-result p1

    if-eqz p1, :cond_0

    invoke-direct {p0}, Lorg/love2d/android/PortraitStorageGate;->launch()V

    goto :goto_1

    :cond_0
    invoke-static {}, Lorg/love2d/android/PortraitExternalStorage;->hasPermission()Z

    move-result p1

    if-nez p1, :cond_2

    invoke-static {}, Lorg/love2d/android/PortraitExternalStorage;->isSupported()Z

    move-result p1

    if-nez p1, :cond_1

    goto :goto_0

    :cond_1
    invoke-direct {p0}, Lorg/love2d/android/PortraitStorageGate;->openSettings()V

    goto :goto_1

    :cond_2
    :goto_0
    invoke-direct {p0}, Lorg/love2d/android/PortraitStorageGate;->begin()V

    :goto_1
    return-void
.end method

.method protected onPause()V
    .locals 1

    invoke-super {p0}, Landroid/app/Activity;->onPause()V

    const/4 v0, 0x0

    iput-boolean v0, p0, Lorg/love2d/android/PortraitStorageGate;->resumed:Z

    const/4 v0, 0x1

    iput-boolean v0, p0, Lorg/love2d/android/PortraitStorageGate;->paused:Z

    return-void
.end method

.method protected onResume()V
    .locals 2

    invoke-super {p0}, Landroid/app/Activity;->onResume()V

    const/4 v0, 0x1

    iput-boolean v0, p0, Lorg/love2d/android/PortraitStorageGate;->resumed:Z

    iget-boolean v1, p0, Lorg/love2d/android/PortraitStorageGate;->launched:Z

    if-nez v1, :cond_5

    iget-boolean v1, p0, Lorg/love2d/android/PortraitStorageGate;->working:Z

    if-eqz v1, :cond_0

    goto :goto_2

    :cond_0
    iget-boolean v1, p0, Lorg/love2d/android/PortraitStorageGate;->paused:Z

    if-nez v1, :cond_1

    return-void

    :cond_1
    invoke-static {p0}, Lorg/love2d/android/PortraitExternalStorage;->isReady(Landroid/content/Context;)Z

    move-result v1

    if-eqz v1, :cond_2

    invoke-direct {p0}, Lorg/love2d/android/PortraitStorageGate;->launch()V

    goto :goto_1

    :cond_2
    invoke-static {}, Lorg/love2d/android/PortraitExternalStorage;->hasPermission()Z

    move-result v1

    if-nez v1, :cond_4

    invoke-static {}, Lorg/love2d/android/PortraitExternalStorage;->isSupported()Z

    move-result v1

    if-nez v1, :cond_3

    goto :goto_0

    :cond_3
    const-string v1, "All files access is required. Grant it in Settings > Apps > Balatro > Permissions."

    invoke-static {p0, v1, v0}, Landroid/widget/Toast;->makeText(Landroid/content/Context;Ljava/lang/CharSequence;I)Landroid/widget/Toast;

    move-result-object v0

    invoke-virtual {v0}, Landroid/widget/Toast;->show()V

    invoke-virtual {p0}, Lorg/love2d/android/PortraitStorageGate;->finish()V

    goto :goto_1

    :cond_4
    :goto_0
    invoke-direct {p0}, Lorg/love2d/android/PortraitStorageGate;->begin()V

    :goto_1
    return-void

    :cond_5
    :goto_2
    return-void
.end method

.method public run()V
    .locals 3

    iget-boolean v0, p0, Lorg/love2d/android/PortraitStorageGate;->working:Z

    if-eqz v0, :cond_0

    :try_start_0
    invoke-virtual {p0}, Lorg/love2d/android/PortraitStorageGate;->getApplicationContext()Landroid/content/Context;

    move-result-object v0

    invoke-static {v0}, Lorg/love2d/android/PortraitExternalStorage;->ensure(Landroid/content/Context;)V
    :try_end_0
    .catchall {:try_start_0 .. :try_end_0} :catchall_0

    goto :goto_0

    :catchall_0
    move-exception v0

    const-string v1, "BalatroPortrait"

    const-string v2, "external storage setup failed"

    invoke-static {v1, v2, v0}, Landroid/util/Log;->w(Ljava/lang/String;Ljava/lang/String;Ljava/lang/Throwable;)I

    :goto_0
    const/4 v0, 0x0

    iput-boolean v0, p0, Lorg/love2d/android/PortraitStorageGate;->working:Z

    iget-boolean v0, p0, Lorg/love2d/android/PortraitStorageGate;->resumed:Z

    if-eqz v0, :cond_1

    iget-object v0, p0, Lorg/love2d/android/PortraitStorageGate;->handler:Landroid/os/Handler;

    invoke-virtual {v0, p0}, Landroid/os/Handler;->post(Ljava/lang/Runnable;)Z

    goto :goto_1

    :cond_0
    invoke-direct {p0}, Lorg/love2d/android/PortraitStorageGate;->launch()V

    :cond_1
    :goto_1
    return-void
.end method
