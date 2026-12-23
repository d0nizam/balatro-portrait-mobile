.class Lorg/love2d/android/PortraitLauncher$14;
.super Ljava/lang/Object;

# interfaces
.implements Ljava/lang/Runnable;

# annotations
.annotation system Ldalvik/annotation/EnclosingClass;
    value = Lorg/love2d/android/PortraitLauncher;
.end annotation

.annotation system Ldalvik/annotation/InnerClass;
    accessFlags = 0x0
    name = null
.end annotation

# instance fields
.field final synthetic this$0:Lorg/love2d/android/PortraitLauncher;

# direct methods
.method constructor <init>(Lorg/love2d/android/PortraitLauncher;)V
    .locals 0
    .annotation system Ldalvik/annotation/MethodParameters;
        accessFlags = {
            0x8010
        }
        names = {
            null
        }
    .end annotation

    iput-object p1, p0, Lorg/love2d/android/PortraitLauncher$14;->this$0:Lorg/love2d/android/PortraitLauncher;

    invoke-direct {p0}, Ljava/lang/Object;-><init>()V

    return-void
.end method

# virtual methods
.method public run()V
    .locals 4

    sget-object v0, Landroid/os/Environment;->DIRECTORY_DOWNLOADS:Ljava/lang/String;

    invoke-static {v0}, Landroid/os/Environment;->getExternalStoragePublicDirectory(Ljava/lang/String;)Ljava/io/File;

    move-result-object v0

    invoke-static {v0}, Lorg/love2d/android/PortraitDiscord;->find(Ljava/io/File;)Ljava/io/File;

    move-result-object v0

    iget-object v1, p0, Lorg/love2d/android/PortraitLauncher$14;->this$0:Lorg/love2d/android/PortraitLauncher;

    invoke-static {v1}, Lorg/love2d/android/PortraitLauncher;->access$800(Lorg/love2d/android/PortraitLauncher;)Z

    move-result v1

    if-nez v1, :cond_3

    const/4 v1, 0x1

    const/4 v2, 0x0

    iget-object v3, p0, Lorg/love2d/android/PortraitLauncher$14;->this$0:Lorg/love2d/android/PortraitLauncher;

    invoke-static {v3}, Lorg/love2d/android/PortraitLauncher;->access$300(Lorg/love2d/android/PortraitLauncher;)Ljava/io/File;

    move-result-object v3

    if-nez v0, :cond_0

    if-eqz v3, :cond_1

    goto :goto_0

    :cond_0
    invoke-virtual {v0, v3}, Ljava/io/File;->equals(Ljava/lang/Object;)Z

    move-result v3

    if-nez v3, :cond_1

    goto :goto_0

    :cond_1
    const/4 v1, 0x0

    :goto_0
    iget-object v3, p0, Lorg/love2d/android/PortraitLauncher$14;->this$0:Lorg/love2d/android/PortraitLauncher;

    invoke-static {v3, v0}, Lorg/love2d/android/PortraitLauncher;->access$302(Lorg/love2d/android/PortraitLauncher;Ljava/io/File;)Ljava/io/File;

    if-eqz v1, :cond_2

    iget-object v3, p0, Lorg/love2d/android/PortraitLauncher$14;->this$0:Lorg/love2d/android/PortraitLauncher;

    invoke-static {v3}, Lorg/love2d/android/PortraitLauncher;->access$1200(Lorg/love2d/android/PortraitLauncher;)V

    :cond_2
    if-eqz v1, :cond_3

    if-eqz v0, :cond_3

    iget-object v0, p0, Lorg/love2d/android/PortraitLauncher$14;->this$0:Lorg/love2d/android/PortraitLauncher;

    invoke-static {v0}, Lorg/love2d/android/PortraitLauncher;->access$3100(Lorg/love2d/android/PortraitLauncher;)Z

    move-result v0

    if-eqz v0, :cond_3

    iget-object v0, p0, Lorg/love2d/android/PortraitLauncher$14;->this$0:Lorg/love2d/android/PortraitLauncher;

    invoke-static {v0, v2}, Lorg/love2d/android/PortraitLauncher;->access$3102(Lorg/love2d/android/PortraitLauncher;Z)Z

    iget-object v0, p0, Lorg/love2d/android/PortraitLauncher$14;->this$0:Lorg/love2d/android/PortraitLauncher;

    invoke-static {v0}, Lorg/love2d/android/PortraitLauncher;->access$3200(Lorg/love2d/android/PortraitLauncher;)Landroid/widget/TextView;

    move-result-object v0

    invoke-virtual {v0}, Landroid/widget/TextView;->performClick()Z

    :cond_3
    iget-object v0, p0, Lorg/love2d/android/PortraitLauncher$14;->this$0:Lorg/love2d/android/PortraitLauncher;

    invoke-static {v0}, Lorg/love2d/android/PortraitLauncher;->access$1600(Lorg/love2d/android/PortraitLauncher;)Landroid/os/Handler;

    move-result-object v0

    const-wide/16 v1, 0x7d0

    invoke-virtual {v0, p0, v1, v2}, Landroid/os/Handler;->postDelayed(Ljava/lang/Runnable;J)Z

    return-void
.end method
