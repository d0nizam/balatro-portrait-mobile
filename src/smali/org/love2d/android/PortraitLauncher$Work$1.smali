.class Lorg/love2d/android/PortraitLauncher$Work$1;
.super Ljava/lang/Object;

# interfaces
.implements Lorg/love2d/android/PortraitInstaller$Progress;

# annotations
.annotation system Ldalvik/annotation/EnclosingMethod;
    value = Lorg/love2d/android/PortraitLauncher$Work;->run()V
.end annotation

.annotation system Ldalvik/annotation/InnerClass;
    accessFlags = 0x0
    name = null
.end annotation

# instance fields
.field private last:I

.field final synthetic this$1:Lorg/love2d/android/PortraitLauncher$Work;

# direct methods
.method constructor <init>(Lorg/love2d/android/PortraitLauncher$Work;)V
    .locals 0
    .annotation system Ldalvik/annotation/MethodParameters;
        accessFlags = {
            0x8010
        }
        names = {
            null
        }
    .end annotation

    iput-object p1, p0, Lorg/love2d/android/PortraitLauncher$Work$1;->this$1:Lorg/love2d/android/PortraitLauncher$Work;

    invoke-direct {p0}, Ljava/lang/Object;-><init>()V

    const/4 p1, -0x1

    iput p1, p0, Lorg/love2d/android/PortraitLauncher$Work$1;->last:I

    return-void
.end method

# virtual methods
.method public at(I)V
    .locals 2

    iget v0, p0, Lorg/love2d/android/PortraitLauncher$Work$1;->last:I

    if-ne p1, v0, :cond_0

    return-void

    :cond_0
    iput p1, p0, Lorg/love2d/android/PortraitLauncher$Work$1;->last:I

    iget-object v0, p0, Lorg/love2d/android/PortraitLauncher$Work$1;->this$1:Lorg/love2d/android/PortraitLauncher$Work;

    iget-object v0, v0, Lorg/love2d/android/PortraitLauncher$Work;->this$0:Lorg/love2d/android/PortraitLauncher;

    invoke-static {v0}, Lorg/love2d/android/PortraitLauncher;->access$1600(Lorg/love2d/android/PortraitLauncher;)Landroid/os/Handler;

    move-result-object v0

    new-instance v1, Lorg/love2d/android/PortraitLauncher$Work$1$1;

    invoke-direct {v1, p0, p1}, Lorg/love2d/android/PortraitLauncher$Work$1$1;-><init>(Lorg/love2d/android/PortraitLauncher$Work$1;I)V

    invoke-virtual {v0, v1}, Landroid/os/Handler;->post(Ljava/lang/Runnable;)Z

    return-void
.end method
