.class Lorg/love2d/android/PortraitStorageGate$1;
.super Ljava/lang/Object;

# interfaces
.implements Ljava/lang/Runnable;

# annotations
.annotation system Ldalvik/annotation/EnclosingMethod;
    value = Lorg/love2d/android/PortraitStorageGate;->move(Z)V
.end annotation

.annotation system Ldalvik/annotation/InnerClass;
    accessFlags = 0x0
    name = null
.end annotation

# instance fields
.field final synthetic this$0:Lorg/love2d/android/PortraitStorageGate;

.field final synthetic val$useOwn:Z

# direct methods
.method constructor <init>(Lorg/love2d/android/PortraitStorageGate;Z)V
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

    iput-object p1, p0, Lorg/love2d/android/PortraitStorageGate$1;->this$0:Lorg/love2d/android/PortraitStorageGate;

    iput-boolean p2, p0, Lorg/love2d/android/PortraitStorageGate$1;->val$useOwn:Z

    invoke-direct {p0}, Ljava/lang/Object;-><init>()V

    return-void
.end method

# virtual methods
.method public run()V
    .locals 3

    :try_start_0
    iget-object v0, p0, Lorg/love2d/android/PortraitStorageGate$1;->this$0:Lorg/love2d/android/PortraitStorageGate;

    invoke-virtual {v0}, Lorg/love2d/android/PortraitStorageGate;->getApplicationContext()Landroid/content/Context;

    move-result-object v0

    iget-boolean v1, p0, Lorg/love2d/android/PortraitStorageGate$1;->val$useOwn:Z

    invoke-static {v0, v1}, Lorg/love2d/android/PortraitExternalStorage;->move(Landroid/content/Context;Z)V
    :try_end_0
    .catch Ljava/lang/Exception; {:try_start_0 .. :try_end_0} :catch_0

    const/4 v0, 0x0

    goto :goto_0

    :catch_0
    move-exception v0

    :goto_0
    iget-object v1, p0, Lorg/love2d/android/PortraitStorageGate$1;->this$0:Lorg/love2d/android/PortraitStorageGate;

    invoke-static {v1}, Lorg/love2d/android/PortraitStorageGate;->access$500(Lorg/love2d/android/PortraitStorageGate;)Landroid/os/Handler;

    move-result-object v1

    new-instance v2, Lorg/love2d/android/PortraitStorageGate$1$1;

    invoke-direct {v2, p0, v0}, Lorg/love2d/android/PortraitStorageGate$1$1;-><init>(Lorg/love2d/android/PortraitStorageGate$1;Ljava/lang/Exception;)V

    invoke-virtual {v1, v2}, Landroid/os/Handler;->post(Ljava/lang/Runnable;)Z

    return-void
.end method
