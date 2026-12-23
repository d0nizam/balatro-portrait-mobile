.class Lorg/love2d/android/PortraitLauncher$9;
.super Lorg/love2d/android/PortraitLauncher$Work;

# annotations
.annotation system Ldalvik/annotation/EnclosingMethod;
    value = Lorg/love2d/android/PortraitLauncher;->look(Z)V
.end annotation

.annotation system Ldalvik/annotation/InnerClass;
    accessFlags = 0x0
    name = null
.end annotation

# instance fields
.field private found:Ljava/util/List;
    .annotation system Ldalvik/annotation/Signature;
        value = {
            "Ljava/util/List<",
            "Lorg/love2d/android/PortraitLauncher$Source;",
            ">;"
        }
    .end annotation
.end field

.field final synthetic this$0:Lorg/love2d/android/PortraitLauncher;

.field final synthetic val$update:Z

# direct methods
.method constructor <init>(Lorg/love2d/android/PortraitLauncher;Z)V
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

    iput-object p1, p0, Lorg/love2d/android/PortraitLauncher$9;->this$0:Lorg/love2d/android/PortraitLauncher;

    iput-boolean p2, p0, Lorg/love2d/android/PortraitLauncher$9;->val$update:Z

    const/4 p2, 0x0

    invoke-direct {p0, p1, p2}, Lorg/love2d/android/PortraitLauncher$Work;-><init>(Lorg/love2d/android/PortraitLauncher;Lorg/love2d/android/PortraitLauncher$1;)V

    new-instance p1, Ljava/util/ArrayList;

    invoke-direct {p1}, Ljava/util/ArrayList;-><init>()V

    iput-object p1, p0, Lorg/love2d/android/PortraitLauncher$9;->found:Ljava/util/List;

    return-void
.end method

# virtual methods
.method done(Ljava/lang/Exception;)V
    .locals 6

    iget-object p1, p0, Lorg/love2d/android/PortraitLauncher$9;->this$0:Lorg/love2d/android/PortraitLauncher;

    invoke-static {p1}, Lorg/love2d/android/PortraitLauncher;->access$1900(Lorg/love2d/android/PortraitLauncher;)Ljava/util/Properties;

    move-result-object p1

    const-string v0, "source"

    const-string v1, ""

    invoke-virtual {p1, v0, v1}, Ljava/util/Properties;->getProperty(Ljava/lang/String;Ljava/lang/String;)Ljava/lang/String;

    move-result-object p1

    iget-object v0, p0, Lorg/love2d/android/PortraitLauncher$9;->this$0:Lorg/love2d/android/PortraitLauncher;

    invoke-static {v0}, Lorg/love2d/android/PortraitLauncher;->access$600(Lorg/love2d/android/PortraitLauncher;)Lorg/love2d/android/PortraitLauncher$Source;

    move-result-object v0

    if-eqz v0, :cond_0

    iget-object p1, p0, Lorg/love2d/android/PortraitLauncher$9;->this$0:Lorg/love2d/android/PortraitLauncher;

    invoke-static {p1}, Lorg/love2d/android/PortraitLauncher;->access$600(Lorg/love2d/android/PortraitLauncher;)Lorg/love2d/android/PortraitLauncher$Source;

    move-result-object p1

    iget-object p1, p1, Lorg/love2d/android/PortraitLauncher$Source;->id:Ljava/lang/String;

    :cond_0
    iget-object v0, p0, Lorg/love2d/android/PortraitLauncher$9;->this$0:Lorg/love2d/android/PortraitLauncher;

    iget-object v1, p0, Lorg/love2d/android/PortraitLauncher$9;->found:Ljava/util/List;

    invoke-static {v0, v1}, Lorg/love2d/android/PortraitLauncher;->access$2002(Lorg/love2d/android/PortraitLauncher;Ljava/util/List;)Ljava/util/List;

    iget-object v0, p0, Lorg/love2d/android/PortraitLauncher$9;->this$0:Lorg/love2d/android/PortraitLauncher;

    invoke-static {v0}, Lorg/love2d/android/PortraitLauncher;->access$2000(Lorg/love2d/android/PortraitLauncher;)Ljava/util/List;

    move-result-object v1

    invoke-interface {v1}, Ljava/util/List;->isEmpty()Z

    move-result v1

    const/4 v2, 0x0

    if-eqz v1, :cond_1

    const/4 v1, 0x0

    goto :goto_0

    :cond_1
    iget-object v1, p0, Lorg/love2d/android/PortraitLauncher$9;->this$0:Lorg/love2d/android/PortraitLauncher;

    invoke-static {v1}, Lorg/love2d/android/PortraitLauncher;->access$2000(Lorg/love2d/android/PortraitLauncher;)Ljava/util/List;

    move-result-object v1

    invoke-interface {v1, v2}, Ljava/util/List;->get(I)Ljava/lang/Object;

    move-result-object v1

    check-cast v1, Lorg/love2d/android/PortraitLauncher$Source;

    :goto_0
    invoke-static {v0, v1}, Lorg/love2d/android/PortraitLauncher;->access$602(Lorg/love2d/android/PortraitLauncher;Lorg/love2d/android/PortraitLauncher$Source;)Lorg/love2d/android/PortraitLauncher$Source;

    iget-object v0, p0, Lorg/love2d/android/PortraitLauncher$9;->this$0:Lorg/love2d/android/PortraitLauncher;

    invoke-static {v0}, Lorg/love2d/android/PortraitLauncher;->access$2000(Lorg/love2d/android/PortraitLauncher;)Ljava/util/List;

    move-result-object v0

    invoke-interface {v0}, Ljava/util/List;->iterator()Ljava/util/Iterator;

    move-result-object v0

    const/4 v1, 0x0

    :cond_2
    :goto_1
    invoke-interface {v0}, Ljava/util/Iterator;->hasNext()Z

    move-result v3

    const/4 v4, 0x1

    if-eqz v3, :cond_3

    invoke-interface {v0}, Ljava/util/Iterator;->next()Ljava/lang/Object;

    move-result-object v3

    check-cast v3, Lorg/love2d/android/PortraitLauncher$Source;

    iget-object v5, v3, Lorg/love2d/android/PortraitLauncher$Source;->id:Ljava/lang/String;

    invoke-virtual {v5, p1}, Ljava/lang/String;->equals(Ljava/lang/Object;)Z

    move-result v5

    if-eqz v5, :cond_2

    iget-object v1, p0, Lorg/love2d/android/PortraitLauncher$9;->this$0:Lorg/love2d/android/PortraitLauncher;

    invoke-static {v1, v3}, Lorg/love2d/android/PortraitLauncher;->access$602(Lorg/love2d/android/PortraitLauncher;Lorg/love2d/android/PortraitLauncher$Source;)Lorg/love2d/android/PortraitLauncher$Source;

    const/4 v1, 0x1

    goto :goto_1

    :cond_3
    iget-boolean p1, p0, Lorg/love2d/android/PortraitLauncher$9;->val$update:Z

    if-eqz p1, :cond_4

    if-nez v1, :cond_4

    iget-object p1, p0, Lorg/love2d/android/PortraitLauncher$9;->this$0:Lorg/love2d/android/PortraitLauncher;

    sget-object v0, Lorg/love2d/android/PortraitText;->GAME_GONE:Lorg/love2d/android/PortraitText;

    new-array v2, v2, [Ljava/lang/Object;

    invoke-virtual {v0, v2}, Lorg/love2d/android/PortraitText;->get([Ljava/lang/Object;)Ljava/lang/String;

    move-result-object v0

    invoke-static {p1, v0}, Lorg/love2d/android/PortraitLauncher;->access$1200(Lorg/love2d/android/PortraitLauncher;Ljava/lang/String;)V

    :cond_4
    iget-object p1, p0, Lorg/love2d/android/PortraitLauncher$9;->this$0:Lorg/love2d/android/PortraitLauncher;

    invoke-static {p1}, Lorg/love2d/android/PortraitLauncher;->access$700(Lorg/love2d/android/PortraitLauncher;)V

    iget-boolean p1, p0, Lorg/love2d/android/PortraitLauncher$9;->val$update:Z

    if-eqz p1, :cond_5

    if-eqz v1, :cond_5

    iget-object p1, p0, Lorg/love2d/android/PortraitLauncher$9;->this$0:Lorg/love2d/android/PortraitLauncher;

    invoke-static {p1, v4}, Lorg/love2d/android/PortraitLauncher;->access$200(Lorg/love2d/android/PortraitLauncher;Z)V

    :cond_5
    return-void
.end method

.method run(Lorg/love2d/android/PortraitInstaller$Progress;)V
    .locals 1

    iget-object p1, p0, Lorg/love2d/android/PortraitLauncher$9;->this$0:Lorg/love2d/android/PortraitLauncher;

    invoke-static {p1}, Lorg/love2d/android/PortraitExternalStorage;->modsFolder(Landroid/content/Context;)Ljava/io/File;

    move-result-object v0

    invoke-static {v0}, Lorg/love2d/android/PortraitInstaller;->hasSteamodded(Ljava/io/File;)Z

    move-result v0

    xor-int/lit8 v0, v0, 0x1

    invoke-static {p1, v0}, Lorg/love2d/android/PortraitLauncher;->access$1502(Lorg/love2d/android/PortraitLauncher;Z)Z

    iget-boolean p1, p0, Lorg/love2d/android/PortraitLauncher$9;->val$update:Z

    if-eqz p1, :cond_0

    iget-object p1, p0, Lorg/love2d/android/PortraitLauncher$9;->this$0:Lorg/love2d/android/PortraitLauncher;

    invoke-static {p1}, Lorg/love2d/android/PortraitLauncher;->access$1600(Lorg/love2d/android/PortraitLauncher;)Lorg/love2d/android/PortraitLauncher$Source;

    move-result-object p1

    goto :goto_0

    :cond_0
    const/4 p1, 0x0

    :goto_0
    if-eqz p1, :cond_1

    iget-object v0, p0, Lorg/love2d/android/PortraitLauncher$9;->this$0:Lorg/love2d/android/PortraitLauncher;

    invoke-static {v0, p1}, Lorg/love2d/android/PortraitLauncher;->access$1700(Lorg/love2d/android/PortraitLauncher;Lorg/love2d/android/PortraitLauncher$Source;)Z

    move-result v0

    if-eqz v0, :cond_1

    invoke-static {p1}, Ljava/util/Collections;->singletonList(Ljava/lang/Object;)Ljava/util/List;

    move-result-object p1

    goto :goto_1

    :cond_1
    iget-object p1, p0, Lorg/love2d/android/PortraitLauncher$9;->this$0:Lorg/love2d/android/PortraitLauncher;

    invoke-static {p1}, Lorg/love2d/android/PortraitLauncher;->access$1800(Lorg/love2d/android/PortraitLauncher;)Ljava/util/List;

    move-result-object p1

    :goto_1
    iput-object p1, p0, Lorg/love2d/android/PortraitLauncher$9;->found:Ljava/util/List;

    return-void
.end method
