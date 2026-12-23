.class Lorg/love2d/android/PortraitStorageGate$1$1;
.super Ljava/lang/Object;

# interfaces
.implements Ljava/lang/Runnable;

# annotations
.annotation system Ldalvik/annotation/EnclosingMethod;
    value = Lorg/love2d/android/PortraitStorageGate$1;->run()V
.end annotation

.annotation system Ldalvik/annotation/InnerClass;
    accessFlags = 0x0
    name = null
.end annotation

# instance fields
.field final synthetic this$1:Lorg/love2d/android/PortraitStorageGate$1;

.field final synthetic val$result:Ljava/lang/Exception;

# direct methods
.method constructor <init>(Lorg/love2d/android/PortraitStorageGate$1;Ljava/lang/Exception;)V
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

    iput-object p1, p0, Lorg/love2d/android/PortraitStorageGate$1$1;->this$1:Lorg/love2d/android/PortraitStorageGate$1;

    iput-object p2, p0, Lorg/love2d/android/PortraitStorageGate$1$1;->val$result:Ljava/lang/Exception;

    invoke-direct {p0}, Ljava/lang/Object;-><init>()V

    return-void
.end method

# virtual methods
.method public run()V
    .locals 2

    iget-object v0, p0, Lorg/love2d/android/PortraitStorageGate$1$1;->val$result:Ljava/lang/Exception;

    if-eqz v0, :cond_0

    iget-object v0, p0, Lorg/love2d/android/PortraitStorageGate$1$1;->this$1:Lorg/love2d/android/PortraitStorageGate$1;

    iget-object v0, v0, Lorg/love2d/android/PortraitStorageGate$1;->this$0:Lorg/love2d/android/PortraitStorageGate;

    iget-object v1, p0, Lorg/love2d/android/PortraitStorageGate$1$1;->val$result:Ljava/lang/Exception;

    invoke-static {v0, v1}, Lorg/love2d/android/PortraitStorageGate;->access$300(Lorg/love2d/android/PortraitStorageGate;Ljava/lang/Exception;)V

    :cond_0
    iget-object v0, p0, Lorg/love2d/android/PortraitStorageGate$1$1;->this$1:Lorg/love2d/android/PortraitStorageGate$1;

    iget-object v0, v0, Lorg/love2d/android/PortraitStorageGate$1;->this$0:Lorg/love2d/android/PortraitStorageGate;

    invoke-static {v0}, Lorg/love2d/android/PortraitStorageGate;->access$400(Lorg/love2d/android/PortraitStorageGate;)V

    return-void
.end method
