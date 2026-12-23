.class Lorg/love2d/android/PortraitLauncher$10;
.super Ljava/lang/Object;

# interfaces
.implements Landroid/view/View$OnClickListener;

# annotations
.annotation system Ldalvik/annotation/EnclosingMethod;
    value = Lorg/love2d/android/PortraitLauncher;->showSources()V
.end annotation

.annotation system Ldalvik/annotation/InnerClass;
    accessFlags = 0x0
    name = null
.end annotation

# instance fields
.field final synthetic this$0:Lorg/love2d/android/PortraitLauncher;

.field final synthetic val$source:Lorg/love2d/android/PortraitLauncher$Source;

# direct methods
.method constructor <init>(Lorg/love2d/android/PortraitLauncher;Lorg/love2d/android/PortraitLauncher$Source;)V
    .locals 0
    .annotation system Ldalvik/annotation/MethodParameters;
        accessFlags = {
            0x8010,
            0x1010
        }
        names = {
            null,
            null
        }
    .end annotation

    .annotation system Ldalvik/annotation/Signature;
        value = {
            "()V"
        }
    .end annotation

    iput-object p1, p0, Lorg/love2d/android/PortraitLauncher$10;->this$0:Lorg/love2d/android/PortraitLauncher;

    iput-object p2, p0, Lorg/love2d/android/PortraitLauncher$10;->val$source:Lorg/love2d/android/PortraitLauncher$Source;

    invoke-direct {p0}, Ljava/lang/Object;-><init>()V

    return-void
.end method

# virtual methods
.method public onClick(Landroid/view/View;)V
    .locals 1

    iget-object p1, p0, Lorg/love2d/android/PortraitLauncher$10;->this$0:Lorg/love2d/android/PortraitLauncher;

    invoke-static {p1}, Lorg/love2d/android/PortraitLauncher;->access$800(Lorg/love2d/android/PortraitLauncher;)Z

    move-result p1

    if-nez p1, :cond_0

    iget-object p1, p0, Lorg/love2d/android/PortraitLauncher$10;->this$0:Lorg/love2d/android/PortraitLauncher;

    iget-object v0, p0, Lorg/love2d/android/PortraitLauncher$10;->val$source:Lorg/love2d/android/PortraitLauncher$Source;

    invoke-static {p1, v0}, Lorg/love2d/android/PortraitLauncher;->access$902(Lorg/love2d/android/PortraitLauncher;Lorg/love2d/android/PortraitLauncher$Source;)Lorg/love2d/android/PortraitLauncher$Source;

    :cond_0
    iget-object p1, p0, Lorg/love2d/android/PortraitLauncher$10;->this$0:Lorg/love2d/android/PortraitLauncher;

    invoke-static {p1}, Lorg/love2d/android/PortraitLauncher;->access$1000(Lorg/love2d/android/PortraitLauncher;)V

    return-void
.end method
