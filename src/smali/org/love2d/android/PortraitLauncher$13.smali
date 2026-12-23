.class Lorg/love2d/android/PortraitLauncher$13;
.super Lorg/love2d/android/PortraitLauncher$Work;

# annotations
.annotation system Ldalvik/annotation/EnclosingMethod;
    value = Lorg/love2d/android/PortraitLauncher;->play()V
.end annotation

.annotation system Ldalvik/annotation/InnerClass;
    accessFlags = 0x0
    name = null
.end annotation

# instance fields
.field final synthetic this$0:Lorg/love2d/android/PortraitLauncher;

# direct methods
.method constructor <init>(Lorg/love2d/android/PortraitLauncher;)V
    .locals 1
    .annotation system Ldalvik/annotation/MethodParameters;
        accessFlags = {
            0x8010
        }
        names = {
            null
        }
    .end annotation

    iput-object p1, p0, Lorg/love2d/android/PortraitLauncher$13;->this$0:Lorg/love2d/android/PortraitLauncher;

    const/4 v0, 0x0

    invoke-direct {p0, p1, v0}, Lorg/love2d/android/PortraitLauncher$Work;-><init>(Lorg/love2d/android/PortraitLauncher;Lorg/love2d/android/PortraitLauncher$1;)V

    return-void
.end method

# virtual methods
.method done(Ljava/lang/Exception;)V
    .locals 4

    if-nez p1, :cond_0

    iget-object p1, p0, Lorg/love2d/android/PortraitLauncher$13;->this$0:Lorg/love2d/android/PortraitLauncher;

    invoke-static {p1}, Lorg/love2d/android/PortraitLauncher;->access$2900(Lorg/love2d/android/PortraitLauncher;)V

    return-void

    :cond_0
    iget-object v0, p0, Lorg/love2d/android/PortraitLauncher$13;->this$0:Lorg/love2d/android/PortraitLauncher;

    sget-object v1, Lorg/love2d/android/PortraitText;->FAILED:Lorg/love2d/android/PortraitText;

    invoke-virtual {p1}, Ljava/lang/Exception;->getMessage()Ljava/lang/String;

    move-result-object p1

    const/4 v2, 0x1

    new-array v2, v2, [Ljava/lang/Object;

    const/4 v3, 0x0

    aput-object p1, v2, v3

    invoke-virtual {v1, v2}, Lorg/love2d/android/PortraitText;->get([Ljava/lang/Object;)Ljava/lang/String;

    move-result-object p1

    invoke-static {v0, p1}, Lorg/love2d/android/PortraitLauncher;->access$1500(Lorg/love2d/android/PortraitLauncher;Ljava/lang/String;)V

    iget-object p1, p0, Lorg/love2d/android/PortraitLauncher$13;->this$0:Lorg/love2d/android/PortraitLauncher;

    invoke-static {p1}, Lorg/love2d/android/PortraitLauncher;->access$1200(Lorg/love2d/android/PortraitLauncher;)V

    return-void
.end method

.method run(Lorg/love2d/android/PortraitInstaller$Progress;)V
    .locals 0
    .annotation system Ldalvik/annotation/Throws;
        value = {
            Ljava/lang/Exception;
        }
    .end annotation

    iget-object p1, p0, Lorg/love2d/android/PortraitLauncher$13;->this$0:Lorg/love2d/android/PortraitLauncher;

    invoke-static {p1}, Lorg/love2d/android/PortraitLauncher;->access$2500(Lorg/love2d/android/PortraitLauncher;)V

    return-void
.end method
