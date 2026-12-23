.class Lorg/love2d/android/PortraitLauncher$15;
.super Ljava/lang/Object;

# interfaces
.implements Lorg/love2d/android/PortraitDiscord$Dexer;

# annotations
.annotation system Ldalvik/annotation/EnclosingMethod;
    value = Lorg/love2d/android/PortraitLauncher;->discord(Ljava/io/File;Lorg/love2d/android/PortraitInstaller$Progress;)V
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

    iput-object p1, p0, Lorg/love2d/android/PortraitLauncher$15;->this$0:Lorg/love2d/android/PortraitLauncher;

    invoke-direct {p0}, Ljava/lang/Object;-><init>()V

    return-void
.end method

# virtual methods
.method public run([Ljava/io/File;Ljava/io/File;)V
    .locals 1
    .annotation system Ldalvik/annotation/Throws;
        value = {
            Ljava/lang/Exception;
        }
    .end annotation

    iget-object v0, p0, Lorg/love2d/android/PortraitLauncher$15;->this$0:Lorg/love2d/android/PortraitLauncher;

    invoke-static {v0, p1, p2}, Lorg/love2d/android/PortraitLauncher;->access$3300(Lorg/love2d/android/PortraitLauncher;[Ljava/io/File;Ljava/io/File;)V

    return-void
.end method
