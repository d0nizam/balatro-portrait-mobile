.class Lorg/love2d/android/PortraitLauncher$4;
.super Ljava/lang/Object;

# interfaces
.implements Landroid/view/View$OnClickListener;

# annotations
.annotation system Ldalvik/annotation/EnclosingMethod;
    value = Lorg/love2d/android/PortraitLauncher;->screen()Landroid/view/View;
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

    iput-object p1, p0, Lorg/love2d/android/PortraitLauncher$4;->this$0:Lorg/love2d/android/PortraitLauncher;

    invoke-direct {p0}, Ljava/lang/Object;-><init>()V

    return-void
.end method

# virtual methods
.method public onClick(Landroid/view/View;)V
    .locals 2

    iget-object p1, p0, Lorg/love2d/android/PortraitLauncher$4;->this$0:Lorg/love2d/android/PortraitLauncher;

    new-instance v0, Landroid/content/Intent;

    invoke-direct {v0}, Landroid/content/Intent;-><init>()V

    iget-object v1, p0, Lorg/love2d/android/PortraitLauncher$4;->this$0:Lorg/love2d/android/PortraitLauncher;

    invoke-static {v1}, Lorg/love2d/android/PortraitLauncher;->access$300(Lorg/love2d/android/PortraitLauncher;)Ljava/io/File;

    move-result-object v1

    invoke-static {v1}, Landroid/net/Uri;->fromFile(Ljava/io/File;)Landroid/net/Uri;

    move-result-object v1

    invoke-virtual {v0, v1}, Landroid/content/Intent;->setData(Landroid/net/Uri;)Landroid/content/Intent;

    move-result-object v0

    const/4 v1, 0x3

    invoke-static {p1, v1, v0}, Lorg/love2d/android/PortraitLauncher;->access$400(Lorg/love2d/android/PortraitLauncher;ILandroid/content/Intent;)V

    return-void
.end method
