.class final Lorg/love2d/android/PortraitLauncher$Source;
.super Ljava/lang/Object;

# annotations
.annotation system Ldalvik/annotation/EnclosingClass;
    value = Lorg/love2d/android/PortraitLauncher;
.end annotation

.annotation system Ldalvik/annotation/InnerClass;
    accessFlags = 0x1a
    name = "Source"
.end annotation

# instance fields
.field error:Ljava/lang/String;

.field final file:Ljava/io/File;

.field final id:Ljava/lang/String;

.field final stamp:Ljava/lang/String;

.field version:Ljava/lang/String;

# direct methods
.method constructor <init>(Ljava/lang/String;Ljava/io/File;Ljava/lang/String;)V
    .locals 0

    invoke-direct {p0}, Ljava/lang/Object;-><init>()V

    iput-object p1, p0, Lorg/love2d/android/PortraitLauncher$Source;->id:Ljava/lang/String;

    iput-object p2, p0, Lorg/love2d/android/PortraitLauncher$Source;->file:Ljava/io/File;

    iput-object p3, p0, Lorg/love2d/android/PortraitLauncher$Source;->stamp:Ljava/lang/String;

    return-void
.end method

# virtual methods
.method label()Ljava/lang/String;
    .locals 7

    iget-object v0, p0, Lorg/love2d/android/PortraitLauncher$Source;->id:Ljava/lang/String;

    new-instance v1, Ljava/lang/StringBuilder;

    const-string v2, "package:"

    invoke-direct {v1, v2}, Ljava/lang/StringBuilder;-><init>(Ljava/lang/String;)V

    invoke-static {}, Lorg/love2d/android/PortraitLauncher;->access$000()[Ljava/lang/String;

    move-result-object v3

    const/4 v4, 0x0

    aget-object v3, v3, v4

    invoke-virtual {v1, v3}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    invoke-virtual {v1}, Ljava/lang/StringBuilder;->toString()Ljava/lang/String;

    move-result-object v1

    invoke-virtual {v0, v1}, Ljava/lang/String;->startsWith(Ljava/lang/String;)Z

    move-result v0

    const/4 v1, 0x1

    if-eqz v0, :cond_0

    sget-object v0, Lorg/love2d/android/PortraitText;->FROM_PLAY:Lorg/love2d/android/PortraitText;

    iget-object v2, p0, Lorg/love2d/android/PortraitLauncher$Source;->version:Ljava/lang/String;

    new-array v1, v1, [Ljava/lang/Object;

    aput-object v2, v1, v4

    invoke-virtual {v0, v1}, Lorg/love2d/android/PortraitText;->get([Ljava/lang/Object;)Ljava/lang/String;

    move-result-object v0

    return-object v0

    :cond_0
    sget-object v0, Lorg/love2d/android/PortraitText;->FROM_FILE:Lorg/love2d/android/PortraitText;

    iget-object v3, p0, Lorg/love2d/android/PortraitLauncher$Source;->version:Ljava/lang/String;

    iget-object v5, p0, Lorg/love2d/android/PortraitLauncher$Source;->id:Ljava/lang/String;

    const/16 v6, 0x2f

    invoke-virtual {v5, v6}, Ljava/lang/String;->lastIndexOf(I)I

    move-result v6

    add-int/2addr v6, v1

    invoke-virtual {v5, v6}, Ljava/lang/String;->substring(I)Ljava/lang/String;

    move-result-object v5

    const-string v6, ""

    invoke-virtual {v5, v2, v6}, Ljava/lang/String;->replace(Ljava/lang/CharSequence;Ljava/lang/CharSequence;)Ljava/lang/String;

    move-result-object v2

    const/4 v5, 0x2

    new-array v5, v5, [Ljava/lang/Object;

    aput-object v3, v5, v4

    aput-object v2, v5, v1

    invoke-virtual {v0, v5}, Lorg/love2d/android/PortraitText;->get([Ljava/lang/Object;)Ljava/lang/String;

    move-result-object v0

    return-object v0
.end method
