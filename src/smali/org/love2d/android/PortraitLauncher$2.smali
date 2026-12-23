.class Lorg/love2d/android/PortraitLauncher$2;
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

    iput-object p1, p0, Lorg/love2d/android/PortraitLauncher$2;->this$0:Lorg/love2d/android/PortraitLauncher;

    invoke-direct {p0}, Ljava/lang/Object;-><init>()V

    return-void
.end method

# virtual methods
.method public onClick(Landroid/view/View;)V
    .locals 3

    iget-object p1, p0, Lorg/love2d/android/PortraitLauncher$2;->this$0:Lorg/love2d/android/PortraitLauncher;

    new-instance v0, Landroid/content/Intent;

    invoke-direct {v0}, Landroid/content/Intent;-><init>()V

    iget-object v1, p0, Lorg/love2d/android/PortraitLauncher$2;->this$0:Lorg/love2d/android/PortraitLauncher;

    const-string v2, "org.love2d.android.PortraitStorageGate"

    invoke-virtual {v0, v1, v2}, Landroid/content/Intent;->setClassName(Landroid/content/Context;Ljava/lang/String;)Landroid/content/Intent;

    move-result-object v0

    const-string v1, "portrait_launcher"

    const/4 v2, 0x1

    invoke-virtual {v0, v1, v2}, Landroid/content/Intent;->putExtra(Ljava/lang/String;Z)Landroid/content/Intent;

    move-result-object v0

    const-string v1, "allow_files"

    invoke-virtual {v0, v1, v2}, Landroid/content/Intent;->putExtra(Ljava/lang/String;Z)Landroid/content/Intent;

    move-result-object v0

    invoke-virtual {p1, v0}, Lorg/love2d/android/PortraitLauncher;->startActivity(Landroid/content/Intent;)V

    iget-object p1, p0, Lorg/love2d/android/PortraitLauncher$2;->this$0:Lorg/love2d/android/PortraitLauncher;

    invoke-virtual {p1}, Lorg/love2d/android/PortraitLauncher;->finish()V

    return-void
.end method
