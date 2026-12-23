.class abstract Lorg/love2d/android/PortraitLauncher$Work;
.super Ljava/lang/Object;

# interfaces
.implements Ljava/lang/Runnable;

# annotations
.annotation system Ldalvik/annotation/EnclosingClass;
    value = Lorg/love2d/android/PortraitLauncher;
.end annotation

.annotation system Ldalvik/annotation/InnerClass;
    accessFlags = 0x402
    name = "Work"
.end annotation

# instance fields
.field private error:Ljava/lang/Exception;

.field final synthetic this$0:Lorg/love2d/android/PortraitLauncher;

# direct methods
.method private constructor <init>(Lorg/love2d/android/PortraitLauncher;)V
    .locals 0
    .annotation system Ldalvik/annotation/MethodParameters;
        accessFlags = {
            0x1010
        }
        names = {
            null
        }
    .end annotation

    iput-object p1, p0, Lorg/love2d/android/PortraitLauncher$Work;->this$0:Lorg/love2d/android/PortraitLauncher;

    invoke-direct {p0}, Ljava/lang/Object;-><init>()V

    return-void
.end method

.method synthetic constructor <init>(Lorg/love2d/android/PortraitLauncher;Lorg/love2d/android/PortraitLauncher$1;)V
    .locals 0

    invoke-direct {p0, p1}, Lorg/love2d/android/PortraitLauncher$Work;-><init>(Lorg/love2d/android/PortraitLauncher;)V

    return-void
.end method

# virtual methods
.method doing()Lorg/love2d/android/PortraitText;
    .locals 1

    const/4 v0, 0x0

    return-object v0
.end method

.method abstract done(Ljava/lang/Exception;)V
.end method

.method public final run()V
    .locals 3

    invoke-static {}, Landroid/os/Looper;->myLooper()Landroid/os/Looper;

    move-result-object v0

    invoke-static {}, Landroid/os/Looper;->getMainLooper()Landroid/os/Looper;

    move-result-object v1

    if-ne v0, v1, :cond_2

    iget-object v0, p0, Lorg/love2d/android/PortraitLauncher$Work;->this$0:Lorg/love2d/android/PortraitLauncher;

    const/4 v1, 0x0

    invoke-static {v0, v1}, Lorg/love2d/android/PortraitLauncher;->access$802(Lorg/love2d/android/PortraitLauncher;Z)Z

    iget-object v0, p0, Lorg/love2d/android/PortraitLauncher$Work;->this$0:Lorg/love2d/android/PortraitLauncher;

    invoke-virtual {v0}, Lorg/love2d/android/PortraitLauncher;->isDestroyed()Z

    move-result v0

    if-eqz v0, :cond_0

    goto :goto_0

    :cond_0
    iget-object v0, p0, Lorg/love2d/android/PortraitLauncher$Work;->error:Ljava/lang/Exception;

    invoke-virtual {p0, v0}, Lorg/love2d/android/PortraitLauncher$Work;->done(Ljava/lang/Exception;)V

    iget-object v0, p0, Lorg/love2d/android/PortraitLauncher$Work;->this$0:Lorg/love2d/android/PortraitLauncher;

    invoke-static {v0}, Lorg/love2d/android/PortraitLauncher;->access$800(Lorg/love2d/android/PortraitLauncher;)Z

    move-result v0

    if-nez v0, :cond_1

    iget-object v0, p0, Lorg/love2d/android/PortraitLauncher$Work;->this$0:Lorg/love2d/android/PortraitLauncher;

    invoke-static {v0}, Lorg/love2d/android/PortraitLauncher;->access$1300(Lorg/love2d/android/PortraitLauncher;)Landroid/content/Intent;

    move-result-object v0

    if-eqz v0, :cond_1

    iget-object v0, p0, Lorg/love2d/android/PortraitLauncher$Work;->this$0:Lorg/love2d/android/PortraitLauncher;

    invoke-static {v0}, Lorg/love2d/android/PortraitLauncher;->access$1300(Lorg/love2d/android/PortraitLauncher;)Landroid/content/Intent;

    move-result-object v0

    iget-object v1, p0, Lorg/love2d/android/PortraitLauncher$Work;->this$0:Lorg/love2d/android/PortraitLauncher;

    const/4 v2, 0x0

    invoke-static {v1, v2}, Lorg/love2d/android/PortraitLauncher;->access$1302(Lorg/love2d/android/PortraitLauncher;Landroid/content/Intent;)Landroid/content/Intent;

    iget-object v1, p0, Lorg/love2d/android/PortraitLauncher$Work;->this$0:Lorg/love2d/android/PortraitLauncher;

    invoke-static {v1}, Lorg/love2d/android/PortraitLauncher;->access$1400(Lorg/love2d/android/PortraitLauncher;)I

    move-result v2

    invoke-static {v1, v2, v0}, Lorg/love2d/android/PortraitLauncher;->access$400(Lorg/love2d/android/PortraitLauncher;ILandroid/content/Intent;)V

    :cond_1
    :goto_0
    return-void

    :cond_2
    :try_start_0
    new-instance v0, Lorg/love2d/android/PortraitLauncher$Work$1;

    invoke-direct {v0, p0}, Lorg/love2d/android/PortraitLauncher$Work$1;-><init>(Lorg/love2d/android/PortraitLauncher$Work;)V

    invoke-virtual {p0, v0}, Lorg/love2d/android/PortraitLauncher$Work;->run(Lorg/love2d/android/PortraitInstaller$Progress;)V
    :try_end_0
    .catch Ljava/lang/Exception; {:try_start_0 .. :try_end_0} :catch_0

    goto :goto_1

    :catch_0
    move-exception v0

    const-string v1, "launcher"

    invoke-static {v1, v0}, Lorg/love2d/android/PortraitExternalStorage;->warn(Ljava/lang/String;Ljava/lang/Throwable;)V

    iput-object v0, p0, Lorg/love2d/android/PortraitLauncher$Work;->error:Ljava/lang/Exception;

    :goto_1
    iget-object v0, p0, Lorg/love2d/android/PortraitLauncher$Work;->this$0:Lorg/love2d/android/PortraitLauncher;

    invoke-static {v0}, Lorg/love2d/android/PortraitLauncher;->access$1600(Lorg/love2d/android/PortraitLauncher;)Landroid/os/Handler;

    move-result-object v0

    invoke-virtual {v0, p0}, Landroid/os/Handler;->post(Ljava/lang/Runnable;)Z

    return-void
.end method

.method abstract run(Lorg/love2d/android/PortraitInstaller$Progress;)V
    .annotation system Ldalvik/annotation/Throws;
        value = {
            Ljava/lang/Exception;
        }
    .end annotation
.end method

.method start()V
    .locals 2

    iget-object v0, p0, Lorg/love2d/android/PortraitLauncher$Work;->this$0:Lorg/love2d/android/PortraitLauncher;

    const/4 v1, 0x1

    invoke-static {v0, v1}, Lorg/love2d/android/PortraitLauncher;->access$802(Lorg/love2d/android/PortraitLauncher;Z)Z

    iget-object v0, p0, Lorg/love2d/android/PortraitLauncher$Work;->this$0:Lorg/love2d/android/PortraitLauncher;

    invoke-static {v0}, Lorg/love2d/android/PortraitLauncher;->access$1100(Lorg/love2d/android/PortraitLauncher;)Landroid/widget/ProgressBar;

    move-result-object v0

    const/4 v1, 0x0

    invoke-virtual {v0, v1}, Landroid/widget/ProgressBar;->setProgress(I)V

    iget-object v0, p0, Lorg/love2d/android/PortraitLauncher$Work;->this$0:Lorg/love2d/android/PortraitLauncher;

    invoke-static {v0}, Lorg/love2d/android/PortraitLauncher;->access$1200(Lorg/love2d/android/PortraitLauncher;)V

    new-instance v0, Ljava/lang/Thread;

    invoke-direct {v0, p0}, Ljava/lang/Thread;-><init>(Ljava/lang/Runnable;)V

    invoke-virtual {v0}, Ljava/lang/Thread;->start()V

    return-void
.end method
