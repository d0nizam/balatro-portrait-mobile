.class Lorg/love2d/android/PortraitLauncher$10;
.super Lorg/love2d/android/PortraitLauncher$Work;

# annotations
.annotation system Ldalvik/annotation/EnclosingMethod;
    value = Lorg/love2d/android/PortraitLauncher;->install(Z)V
.end annotation

.annotation system Ldalvik/annotation/InnerClass;
    accessFlags = 0x0
    name = null
.end annotation

# instance fields
.field private ownSteamodded:Z

.field final synthetic this$0:Lorg/love2d/android/PortraitLauncher;

.field final synthetic val$mods:Z

.field final synthetic val$options:Ljava/util/Set;

.field final synthetic val$source:Lorg/love2d/android/PortraitLauncher$Source;

.field final synthetic val$update:Z

# direct methods
.method constructor <init>(Lorg/love2d/android/PortraitLauncher;ZLorg/love2d/android/PortraitLauncher$Source;Ljava/util/Set;Z)V
    .locals 0
    .annotation system Ldalvik/annotation/MethodParameters;
        accessFlags = {
            0x8010,
            0x1010,
            0x1010,
            0x1010,
            0x1010
        }
        names = {
            null,
            null,
            null,
            null,
            null
        }
    .end annotation

    iput-object p1, p0, Lorg/love2d/android/PortraitLauncher$10;->this$0:Lorg/love2d/android/PortraitLauncher;

    iput-boolean p2, p0, Lorg/love2d/android/PortraitLauncher$10;->val$update:Z

    iput-object p3, p0, Lorg/love2d/android/PortraitLauncher$10;->val$source:Lorg/love2d/android/PortraitLauncher$Source;

    iput-object p4, p0, Lorg/love2d/android/PortraitLauncher$10;->val$options:Ljava/util/Set;

    iput-boolean p5, p0, Lorg/love2d/android/PortraitLauncher$10;->val$mods:Z

    const/4 p2, 0x0

    invoke-direct {p0, p1, p2}, Lorg/love2d/android/PortraitLauncher$Work;-><init>(Lorg/love2d/android/PortraitLauncher;Lorg/love2d/android/PortraitLauncher$1;)V

    return-void
.end method

# virtual methods
.method doing()Lorg/love2d/android/PortraitText;
    .locals 1

    iget-boolean v0, p0, Lorg/love2d/android/PortraitLauncher$10;->val$update:Z

    if-eqz v0, :cond_0

    sget-object v0, Lorg/love2d/android/PortraitText;->UPDATING:Lorg/love2d/android/PortraitText;

    return-object v0

    :cond_0
    sget-object v0, Lorg/love2d/android/PortraitText;->INSTALLING:Lorg/love2d/android/PortraitText;

    return-object v0
.end method

.method done(Ljava/lang/Exception;)V
    .locals 2

    if-eqz p1, :cond_0

    iget-object v0, p0, Lorg/love2d/android/PortraitLauncher$10;->this$0:Lorg/love2d/android/PortraitLauncher;

    iget-object v1, p0, Lorg/love2d/android/PortraitLauncher$10;->val$source:Lorg/love2d/android/PortraitLauncher$Source;

    invoke-static {v0, p1, v1}, Lorg/love2d/android/PortraitLauncher;->access$2900(Lorg/love2d/android/PortraitLauncher;Ljava/lang/Exception;Lorg/love2d/android/PortraitLauncher$Source;)V

    iget-object p1, p0, Lorg/love2d/android/PortraitLauncher$10;->this$0:Lorg/love2d/android/PortraitLauncher;

    invoke-static {p1}, Lorg/love2d/android/PortraitLauncher;->access$400(Lorg/love2d/android/PortraitLauncher;)V

    return-void

    :cond_0
    iget-boolean p1, p0, Lorg/love2d/android/PortraitLauncher$10;->ownSteamodded:Z

    if-eqz p1, :cond_1

    iget-boolean p1, p0, Lorg/love2d/android/PortraitLauncher$10;->val$update:Z

    if-nez p1, :cond_1

    iget-object p1, p0, Lorg/love2d/android/PortraitLauncher$10;->this$0:Lorg/love2d/android/PortraitLauncher;

    invoke-virtual {p1}, Lorg/love2d/android/PortraitLauncher;->getApplicationContext()Landroid/content/Context;

    move-result-object p1

    sget-object v0, Lorg/love2d/android/PortraitText;->OWN_STEAMODDED:Lorg/love2d/android/PortraitText;

    const/4 v1, 0x0

    new-array v1, v1, [Ljava/lang/Object;

    invoke-virtual {v0, v1}, Lorg/love2d/android/PortraitText;->get([Ljava/lang/Object;)Ljava/lang/String;

    move-result-object v0

    const/4 v1, 0x1

    invoke-static {p1, v0, v1}, Landroid/widget/Toast;->makeText(Landroid/content/Context;Ljava/lang/CharSequence;I)Landroid/widget/Toast;

    move-result-object p1

    invoke-virtual {p1}, Landroid/widget/Toast;->show()V

    :cond_1
    iget-object p1, p0, Lorg/love2d/android/PortraitLauncher$10;->this$0:Lorg/love2d/android/PortraitLauncher;

    invoke-static {p1}, Lorg/love2d/android/PortraitLauncher;->access$3000(Lorg/love2d/android/PortraitLauncher;)V

    return-void
.end method

.method run(Lorg/love2d/android/PortraitInstaller$Progress;)V
    .locals 4
    .annotation system Ldalvik/annotation/Throws;
        value = {
            Ljava/lang/Exception;
        }
    .end annotation

    new-instance v0, Lorg/love2d/android/PortraitInstaller$Game;

    iget-object v1, p0, Lorg/love2d/android/PortraitLauncher$10;->val$source:Lorg/love2d/android/PortraitLauncher$Source;

    iget-object v1, v1, Lorg/love2d/android/PortraitLauncher$Source;->file:Ljava/io/File;

    iget-object v2, p0, Lorg/love2d/android/PortraitLauncher$10;->this$0:Lorg/love2d/android/PortraitLauncher;

    invoke-static {v2}, Lorg/love2d/android/PortraitLauncher;->access$2100(Lorg/love2d/android/PortraitLauncher;)Ljava/io/File;

    move-result-object v2

    invoke-direct {v0, v1, v2}, Lorg/love2d/android/PortraitInstaller$Game;-><init>(Ljava/io/File;Ljava/io/File;)V

    :try_start_0
    iget-object v1, p0, Lorg/love2d/android/PortraitLauncher$10;->this$0:Lorg/love2d/android/PortraitLauncher;

    invoke-static {v1}, Lorg/love2d/android/PortraitLauncher;->access$2300(Lorg/love2d/android/PortraitLauncher;)Lorg/love2d/android/PortraitInstaller;

    move-result-object v1

    iget-object v2, p0, Lorg/love2d/android/PortraitLauncher$10;->val$options:Ljava/util/Set;

    iget-object v3, p0, Lorg/love2d/android/PortraitLauncher$10;->this$0:Lorg/love2d/android/PortraitLauncher;

    invoke-static {v3}, Lorg/love2d/android/PortraitLauncher;->access$2200(Landroid/content/Context;)Ljava/io/File;

    move-result-object v3

    invoke-virtual {v1, v0, v2, v3, p1}, Lorg/love2d/android/PortraitInstaller;->build(Lorg/love2d/android/PortraitInstaller$Game;Ljava/util/Set;Ljava/io/File;Lorg/love2d/android/PortraitInstaller$Progress;)V
    :try_end_0
    .catchall {:try_start_0 .. :try_end_0} :catchall_0

    invoke-virtual {v0}, Lorg/love2d/android/PortraitInstaller$Game;->close()V

    iget-boolean p1, p0, Lorg/love2d/android/PortraitLauncher$10;->val$mods:Z

    if-eqz p1, :cond_0

    iget-object p1, p0, Lorg/love2d/android/PortraitLauncher$10;->this$0:Lorg/love2d/android/PortraitLauncher;

    invoke-static {p1}, Lorg/love2d/android/PortraitLauncher;->access$2300(Lorg/love2d/android/PortraitLauncher;)Lorg/love2d/android/PortraitInstaller;

    move-result-object p1

    iget-object v0, p0, Lorg/love2d/android/PortraitLauncher$10;->this$0:Lorg/love2d/android/PortraitLauncher;

    invoke-static {v0}, Lorg/love2d/android/PortraitExternalStorage;->modsFolder(Landroid/content/Context;)Ljava/io/File;

    move-result-object v0

    new-instance v1, Ljava/io/File;

    iget-object v2, p0, Lorg/love2d/android/PortraitLauncher$10;->this$0:Lorg/love2d/android/PortraitLauncher;

    invoke-static {v2}, Lorg/love2d/android/PortraitLauncher;->access$2400(Landroid/content/Context;)Ljava/io/File;

    move-result-object v2

    const-string v3, "steamodded.zip"

    invoke-direct {v1, v2, v3}, Ljava/io/File;-><init>(Ljava/io/File;Ljava/lang/String;)V

    invoke-virtual {p1, v0, v1}, Lorg/love2d/android/PortraitInstaller;->installSteamodded(Ljava/io/File;Ljava/io/File;)Z

    move-result p1

    xor-int/lit8 p1, p1, 0x1

    iput-boolean p1, p0, Lorg/love2d/android/PortraitLauncher$10;->ownSteamodded:Z

    :cond_0
    iget-object p1, p0, Lorg/love2d/android/PortraitLauncher$10;->this$0:Lorg/love2d/android/PortraitLauncher;

    invoke-static {p1}, Lorg/love2d/android/PortraitLauncher;->access$2500(Lorg/love2d/android/PortraitLauncher;)V

    iget-object p1, p0, Lorg/love2d/android/PortraitLauncher$10;->this$0:Lorg/love2d/android/PortraitLauncher;

    invoke-static {p1}, Lorg/love2d/android/PortraitLauncher;->access$1900(Lorg/love2d/android/PortraitLauncher;)Ljava/util/Properties;

    move-result-object p1

    iget-object v0, p0, Lorg/love2d/android/PortraitLauncher$10;->val$source:Lorg/love2d/android/PortraitLauncher$Source;

    iget-object v0, v0, Lorg/love2d/android/PortraitLauncher$Source;->id:Ljava/lang/String;

    const-string v1, "source"

    invoke-virtual {p1, v1, v0}, Ljava/util/Properties;->setProperty(Ljava/lang/String;Ljava/lang/String;)Ljava/lang/Object;

    iget-object p1, p0, Lorg/love2d/android/PortraitLauncher$10;->this$0:Lorg/love2d/android/PortraitLauncher;

    invoke-static {p1}, Lorg/love2d/android/PortraitLauncher;->access$1900(Lorg/love2d/android/PortraitLauncher;)Ljava/util/Properties;

    move-result-object p1

    iget-object v0, p0, Lorg/love2d/android/PortraitLauncher$10;->val$source:Lorg/love2d/android/PortraitLauncher$Source;

    iget-object v0, v0, Lorg/love2d/android/PortraitLauncher$Source;->stamp:Ljava/lang/String;

    const-string v1, "stamp"

    invoke-virtual {p1, v1, v0}, Ljava/util/Properties;->setProperty(Ljava/lang/String;Ljava/lang/String;)Ljava/lang/Object;

    iget-object p1, p0, Lorg/love2d/android/PortraitLauncher$10;->this$0:Lorg/love2d/android/PortraitLauncher;

    invoke-static {p1}, Lorg/love2d/android/PortraitLauncher;->access$1900(Lorg/love2d/android/PortraitLauncher;)Ljava/util/Properties;

    move-result-object p1

    new-instance v0, Ljava/lang/StringBuilder;

    invoke-direct {v0}, Ljava/lang/StringBuilder;-><init>()V

    iget-object v1, p0, Lorg/love2d/android/PortraitLauncher$10;->this$0:Lorg/love2d/android/PortraitLauncher;

    invoke-static {v1}, Lorg/love2d/android/PortraitLauncher;->access$2300(Lorg/love2d/android/PortraitLauncher;)Lorg/love2d/android/PortraitInstaller;

    move-result-object v1

    invoke-virtual {v1}, Lorg/love2d/android/PortraitInstaller;->version()Ljava/lang/String;

    move-result-object v1

    invoke-virtual {v0, v1}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    const-string v1, " "

    invoke-virtual {v0, v1}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    iget-object v1, p0, Lorg/love2d/android/PortraitLauncher$10;->val$source:Lorg/love2d/android/PortraitLauncher$Source;

    iget-object v1, v1, Lorg/love2d/android/PortraitLauncher$Source;->stamp:Ljava/lang/String;

    invoke-virtual {v0, v1}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    invoke-virtual {v0}, Ljava/lang/StringBuilder;->toString()Ljava/lang/String;

    move-result-object v0

    const-string v1, "installed"

    invoke-virtual {p1, v1, v0}, Ljava/util/Properties;->setProperty(Ljava/lang/String;Ljava/lang/String;)Ljava/lang/Object;

    iget-object p1, p0, Lorg/love2d/android/PortraitLauncher$10;->this$0:Lorg/love2d/android/PortraitLauncher;

    invoke-static {p1}, Lorg/love2d/android/PortraitLauncher;->access$1900(Lorg/love2d/android/PortraitLauncher;)Ljava/util/Properties;

    move-result-object p1

    iget-object v0, p0, Lorg/love2d/android/PortraitLauncher$10;->this$0:Lorg/love2d/android/PortraitLauncher;

    invoke-static {v0}, Lorg/love2d/android/PortraitLauncher;->access$2600(Lorg/love2d/android/PortraitLauncher;)Landroid/widget/Switch;

    move-result-object v0

    invoke-virtual {v0}, Landroid/widget/Switch;->isChecked()Z

    move-result v0

    invoke-static {v0}, Ljava/lang/String;->valueOf(Z)Ljava/lang/String;

    move-result-object v0

    const-string v1, "readabletro"

    invoke-virtual {p1, v1, v0}, Ljava/util/Properties;->setProperty(Ljava/lang/String;Ljava/lang/String;)Ljava/lang/Object;

    iget-object p1, p0, Lorg/love2d/android/PortraitLauncher$10;->this$0:Lorg/love2d/android/PortraitLauncher;

    invoke-static {p1}, Lorg/love2d/android/PortraitLauncher;->access$1900(Lorg/love2d/android/PortraitLauncher;)Ljava/util/Properties;

    move-result-object p1

    iget-object v0, p0, Lorg/love2d/android/PortraitLauncher$10;->this$0:Lorg/love2d/android/PortraitLauncher;

    invoke-static {v0}, Lorg/love2d/android/PortraitLauncher;->access$2700(Lorg/love2d/android/PortraitLauncher;)Landroid/widget/Switch;

    move-result-object v0

    invoke-virtual {v0}, Landroid/widget/Switch;->isChecked()Z

    move-result v0

    invoke-static {v0}, Ljava/lang/String;->valueOf(Z)Ljava/lang/String;

    move-result-object v0

    const-string v1, "crt"

    invoke-virtual {p1, v1, v0}, Ljava/util/Properties;->setProperty(Ljava/lang/String;Ljava/lang/String;)Ljava/lang/Object;

    iget-object p1, p0, Lorg/love2d/android/PortraitLauncher$10;->this$0:Lorg/love2d/android/PortraitLauncher;

    invoke-static {p1}, Lorg/love2d/android/PortraitLauncher;->access$1900(Lorg/love2d/android/PortraitLauncher;)Ljava/util/Properties;

    move-result-object p1

    iget-boolean v0, p0, Lorg/love2d/android/PortraitLauncher$10;->val$mods:Z

    invoke-static {v0}, Ljava/lang/String;->valueOf(Z)Ljava/lang/String;

    move-result-object v0

    const-string v1, "steamodded"

    invoke-virtual {p1, v1, v0}, Ljava/util/Properties;->setProperty(Ljava/lang/String;Ljava/lang/String;)Ljava/lang/Object;

    iget-object p1, p0, Lorg/love2d/android/PortraitLauncher$10;->this$0:Lorg/love2d/android/PortraitLauncher;

    invoke-static {p1}, Lorg/love2d/android/PortraitLauncher;->access$1900(Lorg/love2d/android/PortraitLauncher;)Ljava/util/Properties;

    move-result-object p1

    const-string v0, "refused"

    invoke-virtual {p1, v0}, Ljava/util/Properties;->remove(Ljava/lang/Object;)Ljava/lang/Object;

    iget-object p1, p0, Lorg/love2d/android/PortraitLauncher$10;->this$0:Lorg/love2d/android/PortraitLauncher;

    invoke-static {p1}, Lorg/love2d/android/PortraitLauncher;->access$2800(Lorg/love2d/android/PortraitLauncher;)V

    return-void

    :catchall_0
    move-exception p1

    invoke-virtual {v0}, Lorg/love2d/android/PortraitInstaller$Game;->close()V

    throw p1
.end method
