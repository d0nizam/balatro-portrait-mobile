.class Lorg/love2d/android/PortraitLauncher$Work$1$1;
.super Ljava/lang/Object;

# interfaces
.implements Ljava/lang/Runnable;

# annotations
.annotation system Ldalvik/annotation/EnclosingMethod;
    value = Lorg/love2d/android/PortraitLauncher$Work$1;->at(I)V
.end annotation

.annotation system Ldalvik/annotation/InnerClass;
    accessFlags = 0x0
    name = null
.end annotation

# instance fields
.field final synthetic this$2:Lorg/love2d/android/PortraitLauncher$Work$1;

.field final synthetic val$percent:I

# direct methods
.method constructor <init>(Lorg/love2d/android/PortraitLauncher$Work$1;I)V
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

    iput-object p1, p0, Lorg/love2d/android/PortraitLauncher$Work$1$1;->this$2:Lorg/love2d/android/PortraitLauncher$Work$1;

    iput p2, p0, Lorg/love2d/android/PortraitLauncher$Work$1$1;->val$percent:I

    invoke-direct {p0}, Ljava/lang/Object;-><init>()V

    return-void
.end method

# virtual methods
.method public run()V
    .locals 5

    iget-object v0, p0, Lorg/love2d/android/PortraitLauncher$Work$1$1;->this$2:Lorg/love2d/android/PortraitLauncher$Work$1;

    iget-object v0, v0, Lorg/love2d/android/PortraitLauncher$Work$1;->this$1:Lorg/love2d/android/PortraitLauncher$Work;

    iget-object v0, v0, Lorg/love2d/android/PortraitLauncher$Work;->this$0:Lorg/love2d/android/PortraitLauncher;

    invoke-static {v0}, Lorg/love2d/android/PortraitLauncher;->access$1100(Lorg/love2d/android/PortraitLauncher;)Landroid/widget/ProgressBar;

    move-result-object v0

    iget v1, p0, Lorg/love2d/android/PortraitLauncher$Work$1$1;->val$percent:I

    invoke-virtual {v0, v1}, Landroid/widget/ProgressBar;->setProgress(I)V

    iget-object v0, p0, Lorg/love2d/android/PortraitLauncher$Work$1$1;->this$2:Lorg/love2d/android/PortraitLauncher$Work$1;

    iget-object v0, v0, Lorg/love2d/android/PortraitLauncher$Work$1;->this$1:Lorg/love2d/android/PortraitLauncher$Work;

    invoke-virtual {v0}, Lorg/love2d/android/PortraitLauncher$Work;->doing()Lorg/love2d/android/PortraitText;

    move-result-object v0

    if-eqz v0, :cond_0

    iget-object v0, p0, Lorg/love2d/android/PortraitLauncher$Work$1$1;->this$2:Lorg/love2d/android/PortraitLauncher$Work$1;

    iget-object v0, v0, Lorg/love2d/android/PortraitLauncher$Work$1;->this$1:Lorg/love2d/android/PortraitLauncher$Work;

    iget-object v0, v0, Lorg/love2d/android/PortraitLauncher$Work;->this$0:Lorg/love2d/android/PortraitLauncher;

    iget-object v1, p0, Lorg/love2d/android/PortraitLauncher$Work$1$1;->this$2:Lorg/love2d/android/PortraitLauncher$Work$1;

    iget-object v1, v1, Lorg/love2d/android/PortraitLauncher$Work$1;->this$1:Lorg/love2d/android/PortraitLauncher$Work;

    invoke-virtual {v1}, Lorg/love2d/android/PortraitLauncher$Work;->doing()Lorg/love2d/android/PortraitText;

    move-result-object v1

    iget v2, p0, Lorg/love2d/android/PortraitLauncher$Work$1$1;->val$percent:I

    invoke-static {v2}, Ljava/lang/String;->valueOf(I)Ljava/lang/String;

    move-result-object v2

    const/4 v3, 0x1

    new-array v3, v3, [Ljava/lang/Object;

    const/4 v4, 0x0

    aput-object v2, v3, v4

    invoke-virtual {v1, v3}, Lorg/love2d/android/PortraitText;->get([Ljava/lang/Object;)Ljava/lang/String;

    move-result-object v1

    invoke-static {v0, v1}, Lorg/love2d/android/PortraitLauncher;->access$1500(Lorg/love2d/android/PortraitLauncher;Ljava/lang/String;)V

    :cond_0
    iget-object v0, p0, Lorg/love2d/android/PortraitLauncher$Work$1$1;->this$2:Lorg/love2d/android/PortraitLauncher$Work$1;

    iget-object v0, v0, Lorg/love2d/android/PortraitLauncher$Work$1;->this$1:Lorg/love2d/android/PortraitLauncher$Work;

    iget-object v0, v0, Lorg/love2d/android/PortraitLauncher$Work;->this$0:Lorg/love2d/android/PortraitLauncher;

    invoke-static {v0}, Lorg/love2d/android/PortraitLauncher;->access$1200(Lorg/love2d/android/PortraitLauncher;)V

    return-void
.end method
