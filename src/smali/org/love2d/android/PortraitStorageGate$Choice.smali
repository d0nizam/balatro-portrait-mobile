.class final Lorg/love2d/android/PortraitStorageGate$Choice;
.super Ljava/lang/Object;

# interfaces
.implements Landroid/content/DialogInterface$OnClickListener;

# annotations
.annotation system Ldalvik/annotation/EnclosingClass;
    value = Lorg/love2d/android/PortraitStorageGate;
.end annotation

.annotation system Ldalvik/annotation/InnerClass;
    accessFlags = 0x12
    name = "Choice"
.end annotation

# instance fields
.field private final choice:I

.field final synthetic this$0:Lorg/love2d/android/PortraitStorageGate;

# direct methods
.method constructor <init>(Lorg/love2d/android/PortraitStorageGate;I)V
    .locals 0
    .annotation system Ldalvik/annotation/MethodParameters;
        accessFlags = {
            0x1010,
            0x0
        }
        names = {
            null,
            null
        }
    .end annotation

    iput-object p1, p0, Lorg/love2d/android/PortraitStorageGate$Choice;->this$0:Lorg/love2d/android/PortraitStorageGate;

    invoke-direct {p0}, Ljava/lang/Object;-><init>()V

    iput p2, p0, Lorg/love2d/android/PortraitStorageGate$Choice;->choice:I

    return-void
.end method

# virtual methods
.method public onClick(Landroid/content/DialogInterface;I)V
    .locals 2

    iget p1, p0, Lorg/love2d/android/PortraitStorageGate$Choice;->choice:I

    if-nez p1, :cond_0

    iget-object p1, p0, Lorg/love2d/android/PortraitStorageGate$Choice;->this$0:Lorg/love2d/android/PortraitStorageGate;

    invoke-static {p1}, Lorg/love2d/android/PortraitStorageGate;->access$000(Lorg/love2d/android/PortraitStorageGate;)V

    return-void

    :cond_0
    const/4 p2, 0x1

    if-ne p1, p2, :cond_1

    iget-object p1, p0, Lorg/love2d/android/PortraitStorageGate$Choice;->this$0:Lorg/love2d/android/PortraitStorageGate;

    invoke-static {p1}, Lorg/love2d/android/PortraitStorageGate;->access$100(Lorg/love2d/android/PortraitStorageGate;)V

    return-void

    :cond_1
    iget-object v0, p0, Lorg/love2d/android/PortraitStorageGate$Choice;->this$0:Lorg/love2d/android/PortraitStorageGate;

    const/4 v1, 0x2

    if-ne p1, v1, :cond_2

    goto :goto_0

    :cond_2
    const/4 p2, 0x0

    :goto_0
    invoke-static {v0, p2}, Lorg/love2d/android/PortraitStorageGate;->access$200(Lorg/love2d/android/PortraitStorageGate;Z)V

    return-void
.end method
