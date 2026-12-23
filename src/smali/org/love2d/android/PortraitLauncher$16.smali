.class Lorg/love2d/android/PortraitLauncher$16;
.super Lorg/love2d/android/PortraitLauncher$Work;

# annotations
.annotation system Ldalvik/annotation/EnclosingMethod;
    value = Lorg/love2d/android/PortraitLauncher;->take(ILandroid/content/Intent;)V
.end annotation

.annotation system Ldalvik/annotation/InnerClass;
    accessFlags = 0x0
    name = null
.end annotation

# instance fields
.field private name:Ljava/lang/String;

.field private profiles:Ljava/lang/String;

.field private source:Lorg/love2d/android/PortraitLauncher$Source;

.field final synthetic this$0:Lorg/love2d/android/PortraitLauncher;

.field final synthetic val$uri:Landroid/net/Uri;

.field final synthetic val$what:I

# direct methods
.method constructor <init>(Lorg/love2d/android/PortraitLauncher;ILandroid/net/Uri;)V
    .locals 0
    .annotation system Ldalvik/annotation/MethodParameters;
        accessFlags = {
            0x8010,
            0x1010,
            0x1010
        }
        names = {
            null,
            null,
            null
        }
    .end annotation

    iput-object p1, p0, Lorg/love2d/android/PortraitLauncher$16;->this$0:Lorg/love2d/android/PortraitLauncher;

    iput p2, p0, Lorg/love2d/android/PortraitLauncher$16;->val$what:I

    iput-object p3, p0, Lorg/love2d/android/PortraitLauncher$16;->val$uri:Landroid/net/Uri;

    const/4 p2, 0x0

    invoke-direct {p0, p1, p2}, Lorg/love2d/android/PortraitLauncher$Work;-><init>(Lorg/love2d/android/PortraitLauncher;Lorg/love2d/android/PortraitLauncher$1;)V

    const-string p1, "Balatro"

    iput-object p1, p0, Lorg/love2d/android/PortraitLauncher$16;->name:Ljava/lang/String;

    const-string p1, ""

    iput-object p1, p0, Lorg/love2d/android/PortraitLauncher$16;->profiles:Ljava/lang/String;

    return-void
.end method

# virtual methods
.method doing()Lorg/love2d/android/PortraitText;
    .locals 2

    iget v0, p0, Lorg/love2d/android/PortraitLauncher$16;->val$what:I

    const/4 v1, 0x3

    if-ne v0, v1, :cond_0

    sget-object v0, Lorg/love2d/android/PortraitText;->DISCORD_COPYING:Lorg/love2d/android/PortraitText;

    return-object v0

    :cond_0
    sget-object v0, Lorg/love2d/android/PortraitText;->COPYING:Lorg/love2d/android/PortraitText;

    return-object v0
.end method

.method done(Ljava/lang/Exception;)V
    .locals 5

    iget v0, p0, Lorg/love2d/android/PortraitLauncher$16;->val$what:I

    const/4 v1, 0x3

    const-string v2, ""

    const/4 v3, 0x1

    const/4 v4, 0x0

    if-ne v0, v1, :cond_2

    iget-object v0, p0, Lorg/love2d/android/PortraitLauncher$16;->this$0:Lorg/love2d/android/PortraitLauncher;

    if-nez p1, :cond_0

    goto :goto_0

    :cond_0
    instance-of v1, p1, Lorg/love2d/android/PortraitDiscord$Refused;

    if-eqz v1, :cond_1

    invoke-virtual {p1}, Ljava/lang/Exception;->getMessage()Ljava/lang/String;

    move-result-object v2

    goto :goto_0

    :cond_1
    sget-object v1, Lorg/love2d/android/PortraitText;->FAILED:Lorg/love2d/android/PortraitText;

    invoke-virtual {p1}, Ljava/lang/Exception;->getMessage()Ljava/lang/String;

    move-result-object p1

    new-array v2, v3, [Ljava/lang/Object;

    aput-object p1, v2, v4

    invoke-virtual {v1, v2}, Lorg/love2d/android/PortraitText;->get([Ljava/lang/Object;)Ljava/lang/String;

    move-result-object v2

    :goto_0
    invoke-static {v0, v2}, Lorg/love2d/android/PortraitLauncher;->access$1500(Lorg/love2d/android/PortraitLauncher;Ljava/lang/String;)V

    iget-object p1, p0, Lorg/love2d/android/PortraitLauncher$16;->this$0:Lorg/love2d/android/PortraitLauncher;

    invoke-static {p1}, Lorg/love2d/android/PortraitLauncher;->access$1200(Lorg/love2d/android/PortraitLauncher;)V

    return-void

    :cond_2
    const/4 v1, 0x2

    if-ne v0, v1, :cond_5

    iget-object v0, p0, Lorg/love2d/android/PortraitLauncher$16;->this$0:Lorg/love2d/android/PortraitLauncher;

    if-nez p1, :cond_3

    iget-object p1, p0, Lorg/love2d/android/PortraitLauncher$16;->profiles:Ljava/lang/String;

    invoke-virtual {p1}, Ljava/lang/String;->isEmpty()Z

    move-result p1

    if-nez p1, :cond_3

    const/4 p1, 0x1

    goto :goto_1

    :cond_3
    const/4 p1, 0x0

    :goto_1
    invoke-static {v0, p1}, Lorg/love2d/android/PortraitLauncher;->access$3902(Lorg/love2d/android/PortraitLauncher;Z)Z

    iget-object p1, p0, Lorg/love2d/android/PortraitLauncher$16;->this$0:Lorg/love2d/android/PortraitLauncher;

    invoke-static {p1}, Lorg/love2d/android/PortraitLauncher;->access$4000(Lorg/love2d/android/PortraitLauncher;)Landroid/widget/TextView;

    move-result-object p1

    iget-object v0, p0, Lorg/love2d/android/PortraitLauncher$16;->this$0:Lorg/love2d/android/PortraitLauncher;

    invoke-static {v0}, Lorg/love2d/android/PortraitLauncher;->access$3900(Lorg/love2d/android/PortraitLauncher;)Z

    move-result v0

    if-eqz v0, :cond_4

    sget-object v0, Lorg/love2d/android/PortraitText;->SAVE_CHOSEN:Lorg/love2d/android/PortraitText;

    iget-object v1, p0, Lorg/love2d/android/PortraitLauncher$16;->profiles:Ljava/lang/String;

    new-array v3, v3, [Ljava/lang/Object;

    aput-object v1, v3, v4

    invoke-virtual {v0, v3}, Lorg/love2d/android/PortraitText;->get([Ljava/lang/Object;)Ljava/lang/String;

    move-result-object v0

    goto :goto_2

    :cond_4
    sget-object v0, Lorg/love2d/android/PortraitText;->NO_SAVE:Lorg/love2d/android/PortraitText;

    new-array v1, v4, [Ljava/lang/Object;

    invoke-virtual {v0, v1}, Lorg/love2d/android/PortraitText;->get([Ljava/lang/Object;)Ljava/lang/String;

    move-result-object v0

    :goto_2
    invoke-virtual {p1, v0}, Landroid/widget/TextView;->setText(Ljava/lang/CharSequence;)V

    iget-object p1, p0, Lorg/love2d/android/PortraitLauncher$16;->this$0:Lorg/love2d/android/PortraitLauncher;

    invoke-static {p1, v2}, Lorg/love2d/android/PortraitLauncher;->access$1500(Lorg/love2d/android/PortraitLauncher;Ljava/lang/String;)V

    iget-object p1, p0, Lorg/love2d/android/PortraitLauncher$16;->this$0:Lorg/love2d/android/PortraitLauncher;

    invoke-static {p1}, Lorg/love2d/android/PortraitLauncher;->access$1200(Lorg/love2d/android/PortraitLauncher;)V

    return-void

    :cond_5
    if-eqz p1, :cond_7

    iget-object v0, p0, Lorg/love2d/android/PortraitLauncher$16;->this$0:Lorg/love2d/android/PortraitLauncher;

    instance-of v1, p1, Lorg/love2d/android/PortraitInstaller$NotUsable;

    if-eqz v1, :cond_6

    sget-object p1, Lorg/love2d/android/PortraitText;->NOT_BALATRO:Lorg/love2d/android/PortraitText;

    iget-object v1, p0, Lorg/love2d/android/PortraitLauncher$16;->name:Ljava/lang/String;

    new-array v2, v3, [Ljava/lang/Object;

    aput-object v1, v2, v4

    invoke-virtual {p1, v2}, Lorg/love2d/android/PortraitText;->get([Ljava/lang/Object;)Ljava/lang/String;

    move-result-object p1

    goto :goto_3

    :cond_6
    sget-object v1, Lorg/love2d/android/PortraitText;->FAILED:Lorg/love2d/android/PortraitText;

    invoke-virtual {p1}, Ljava/lang/Exception;->getMessage()Ljava/lang/String;

    move-result-object p1

    new-array v2, v3, [Ljava/lang/Object;

    aput-object p1, v2, v4

    invoke-virtual {v1, v2}, Lorg/love2d/android/PortraitText;->get([Ljava/lang/Object;)Ljava/lang/String;

    move-result-object p1

    :goto_3
    invoke-static {v0, p1}, Lorg/love2d/android/PortraitLauncher;->access$1500(Lorg/love2d/android/PortraitLauncher;Ljava/lang/String;)V

    iget-object p1, p0, Lorg/love2d/android/PortraitLauncher$16;->this$0:Lorg/love2d/android/PortraitLauncher;

    invoke-static {p1, v4}, Lorg/love2d/android/PortraitLauncher;->access$4100(Lorg/love2d/android/PortraitLauncher;Z)V

    return-void

    :cond_7
    iget-object p1, p0, Lorg/love2d/android/PortraitLauncher$16;->this$0:Lorg/love2d/android/PortraitLauncher;

    invoke-static {p1, v2}, Lorg/love2d/android/PortraitLauncher;->access$1500(Lorg/love2d/android/PortraitLauncher;Ljava/lang/String;)V

    iget-object p1, p0, Lorg/love2d/android/PortraitLauncher$16;->this$0:Lorg/love2d/android/PortraitLauncher;

    iget-object v0, p0, Lorg/love2d/android/PortraitLauncher$16;->source:Lorg/love2d/android/PortraitLauncher$Source;

    invoke-static {p1, v0}, Lorg/love2d/android/PortraitLauncher;->access$902(Lorg/love2d/android/PortraitLauncher;Lorg/love2d/android/PortraitLauncher$Source;)Lorg/love2d/android/PortraitLauncher$Source;

    iget-object p1, p0, Lorg/love2d/android/PortraitLauncher$16;->this$0:Lorg/love2d/android/PortraitLauncher;

    invoke-static {p1, v4}, Lorg/love2d/android/PortraitLauncher;->access$4100(Lorg/love2d/android/PortraitLauncher;Z)V

    return-void
.end method

.method run(Lorg/love2d/android/PortraitInstaller$Progress;)V
    .locals 7
    .annotation system Ldalvik/annotation/Throws;
        value = {
            Ljava/lang/Exception;
        }
    .end annotation

    iget-object v0, p0, Lorg/love2d/android/PortraitLauncher$16;->val$uri:Landroid/net/Uri;

    invoke-virtual {v0}, Landroid/net/Uri;->getScheme()Ljava/lang/String;

    move-result-object v0

    const-string v1, "file"

    invoke-virtual {v1, v0}, Ljava/lang/String;->equals(Ljava/lang/Object;)Z

    move-result v0

    if-eqz v0, :cond_0

    iget-object v0, p0, Lorg/love2d/android/PortraitLauncher$16;->this$0:Lorg/love2d/android/PortraitLauncher;

    new-instance v1, Ljava/io/File;

    iget-object v2, p0, Lorg/love2d/android/PortraitLauncher$16;->val$uri:Landroid/net/Uri;

    invoke-virtual {v2}, Landroid/net/Uri;->getPath()Ljava/lang/String;

    move-result-object v2

    invoke-direct {v1, v2}, Ljava/io/File;-><init>(Ljava/lang/String;)V

    invoke-static {v0, v1, p1}, Lorg/love2d/android/PortraitLauncher;->access$3400(Lorg/love2d/android/PortraitLauncher;Ljava/io/File;Lorg/love2d/android/PortraitInstaller$Progress;)V

    return-void

    :cond_0
    iget-object v0, p0, Lorg/love2d/android/PortraitLauncher$16;->this$0:Lorg/love2d/android/PortraitLauncher;

    invoke-virtual {v0}, Lorg/love2d/android/PortraitLauncher;->getContentResolver()Landroid/content/ContentResolver;

    move-result-object v1

    iget-object v2, p0, Lorg/love2d/android/PortraitLauncher$16;->val$uri:Landroid/net/Uri;

    const/4 v5, 0x0

    const/4 v6, 0x0

    const/4 v3, 0x0

    const/4 v4, 0x0

    invoke-virtual/range {v1 .. v6}, Landroid/content/ContentResolver;->query(Landroid/net/Uri;[Ljava/lang/String;Ljava/lang/String;[Ljava/lang/String;Ljava/lang/String;)Landroid/database/Cursor;

    move-result-object v1

    const-wide/16 v2, 0x0

    if-eqz v1, :cond_3

    :try_start_0
    invoke-interface {v1}, Landroid/database/Cursor;->moveToFirst()Z

    move-result v0

    if-eqz v0, :cond_2

    const-string v0, "_display_name"

    invoke-interface {v1, v0}, Landroid/database/Cursor;->getColumnIndex(Ljava/lang/String;)I

    move-result v0

    if-ltz v0, :cond_1

    invoke-interface {v1, v0}, Landroid/database/Cursor;->getString(I)Ljava/lang/String;

    move-result-object v4

    if-eqz v4, :cond_1

    invoke-interface {v1, v0}, Landroid/database/Cursor;->getString(I)Ljava/lang/String;

    move-result-object v0

    iput-object v0, p0, Lorg/love2d/android/PortraitLauncher$16;->name:Ljava/lang/String;

    :cond_1
    const-string v0, "_size"

    invoke-interface {v1, v0}, Landroid/database/Cursor;->getColumnIndex(Ljava/lang/String;)I

    move-result v0

    if-ltz v0, :cond_2

    invoke-interface {v1, v0}, Landroid/database/Cursor;->getLong(I)J

    move-result-wide v2
    :try_end_0
    .catchall {:try_start_0 .. :try_end_0} :catchall_0

    :cond_2
    invoke-interface {v1}, Landroid/database/Cursor;->close()V

    goto :goto_0

    :catchall_0
    move-exception v0

    move-object p1, v0

    invoke-interface {v1}, Landroid/database/Cursor;->close()V

    throw p1

    :cond_3
    :goto_0
    iget-object v0, p0, Lorg/love2d/android/PortraitLauncher$16;->name:Ljava/lang/String;

    const-string v1, "[/\\\\]"

    const-string v4, "_"

    invoke-virtual {v0, v1, v4}, Ljava/lang/String;->replaceAll(Ljava/lang/String;Ljava/lang/String;)Ljava/lang/String;

    move-result-object v0

    iput-object v0, p0, Lorg/love2d/android/PortraitLauncher$16;->name:Ljava/lang/String;

    new-instance v0, Lorg/love2d/android/PortraitFiles$Counted;

    iget-object v1, p0, Lorg/love2d/android/PortraitLauncher$16;->this$0:Lorg/love2d/android/PortraitLauncher;

    invoke-virtual {v1}, Lorg/love2d/android/PortraitLauncher;->getContentResolver()Landroid/content/ContentResolver;

    move-result-object v1

    iget-object v4, p0, Lorg/love2d/android/PortraitLauncher$16;->val$uri:Landroid/net/Uri;

    invoke-virtual {v1, v4}, Landroid/content/ContentResolver;->openInputStream(Landroid/net/Uri;)Ljava/io/InputStream;

    move-result-object v1

    invoke-direct {v0, v1, v2, v3, p1}, Lorg/love2d/android/PortraitFiles$Counted;-><init>(Ljava/io/InputStream;JLorg/love2d/android/PortraitInstaller$Progress;)V

    iget v1, p0, Lorg/love2d/android/PortraitLauncher$16;->val$what:I

    const/4 v2, 0x3

    if-ne v1, v2, :cond_4

    new-instance v1, Ljava/io/File;

    iget-object v2, p0, Lorg/love2d/android/PortraitLauncher$16;->this$0:Lorg/love2d/android/PortraitLauncher;

    invoke-static {v2}, Lorg/love2d/android/PortraitLauncher;->access$2400(Landroid/content/Context;)Ljava/io/File;

    move-result-object v2

    const-string v3, "discord.chosen"

    invoke-direct {v1, v2, v3}, Ljava/io/File;-><init>(Ljava/io/File;Ljava/lang/String;)V

    :try_start_1
    invoke-static {v0, v1}, Lorg/love2d/android/PortraitFiles;->write(Ljava/io/InputStream;Ljava/io/File;)V

    iget-object v0, p0, Lorg/love2d/android/PortraitLauncher$16;->this$0:Lorg/love2d/android/PortraitLauncher;

    invoke-static {v0, v1, p1}, Lorg/love2d/android/PortraitLauncher;->access$3400(Lorg/love2d/android/PortraitLauncher;Ljava/io/File;Lorg/love2d/android/PortraitInstaller$Progress;)V
    :try_end_1
    .catchall {:try_start_1 .. :try_end_1} :catchall_1

    invoke-virtual {v1}, Ljava/io/File;->delete()Z

    return-void

    :catchall_1
    move-exception v0

    move-object p1, v0

    invoke-virtual {v1}, Ljava/io/File;->delete()Z

    throw p1

    :cond_4
    const/4 p1, 0x2

    if-ne v1, p1, :cond_8

    iget-object p1, p0, Lorg/love2d/android/PortraitLauncher$16;->this$0:Lorg/love2d/android/PortraitLauncher;

    invoke-static {p1}, Lorg/love2d/android/PortraitLauncher;->access$3500(Lorg/love2d/android/PortraitLauncher;)Ljava/io/File;

    move-result-object p1

    invoke-static {v0, p1}, Lorg/love2d/android/PortraitFiles;->write(Ljava/io/InputStream;Ljava/io/File;)V

    new-instance p1, Lorg/love2d/android/PortraitZip;

    iget-object v0, p0, Lorg/love2d/android/PortraitLauncher$16;->this$0:Lorg/love2d/android/PortraitLauncher;

    invoke-static {v0}, Lorg/love2d/android/PortraitLauncher;->access$3500(Lorg/love2d/android/PortraitLauncher;)Ljava/io/File;

    move-result-object v0

    invoke-direct {p1, v0}, Lorg/love2d/android/PortraitZip;-><init>(Ljava/io/File;)V

    :try_start_2
    invoke-static {p1}, Lorg/love2d/android/PortraitInstaller;->findSaves(Lorg/love2d/android/PortraitZip;)Ljava/util/Map;

    move-result-object v0

    invoke-interface {v0}, Ljava/util/Map;->entrySet()Ljava/util/Set;

    move-result-object v0

    invoke-interface {v0}, Ljava/util/Set;->iterator()Ljava/util/Iterator;

    move-result-object v0

    :cond_5
    :goto_1
    invoke-interface {v0}, Ljava/util/Iterator;->hasNext()Z

    move-result v1

    if-eqz v1, :cond_7

    invoke-interface {v0}, Ljava/util/Iterator;->next()Ljava/lang/Object;

    move-result-object v1

    check-cast v1, Ljava/util/Map$Entry;

    invoke-interface {v1}, Ljava/util/Map$Entry;->getKey()Ljava/lang/Object;

    move-result-object v2

    check-cast v2, Ljava/lang/String;

    const/4 v3, 0x0

    const/4 v4, 0x1

    invoke-virtual {v2, v3, v4}, Ljava/lang/String;->substring(II)Ljava/lang/String;

    move-result-object v2

    invoke-interface {v1}, Ljava/util/Map$Entry;->getKey()Ljava/lang/Object;

    move-result-object v1

    check-cast v1, Ljava/lang/String;

    const-string v3, "/profile.jkr"

    invoke-virtual {v1, v3}, Ljava/lang/String;->endsWith(Ljava/lang/String;)Z

    move-result v1

    if-eqz v1, :cond_5

    new-instance v1, Ljava/lang/StringBuilder;

    invoke-direct {v1}, Ljava/lang/StringBuilder;-><init>()V

    iget-object v3, p0, Lorg/love2d/android/PortraitLauncher$16;->profiles:Ljava/lang/String;

    invoke-virtual {v1, v3}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    iget-object v3, p0, Lorg/love2d/android/PortraitLauncher$16;->profiles:Ljava/lang/String;

    invoke-virtual {v3}, Ljava/lang/String;->isEmpty()Z

    move-result v3

    if-eqz v3, :cond_6

    const-string v3, ""

    goto :goto_2

    :cond_6
    const-string v3, ", "

    :goto_2
    invoke-virtual {v1, v3}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    invoke-virtual {v1, v2}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    invoke-virtual {v1}, Ljava/lang/StringBuilder;->toString()Ljava/lang/String;

    move-result-object v1

    iput-object v1, p0, Lorg/love2d/android/PortraitLauncher$16;->profiles:Ljava/lang/String;
    :try_end_2
    .catchall {:try_start_2 .. :try_end_2} :catchall_2

    goto :goto_1

    :cond_7
    invoke-virtual {p1}, Lorg/love2d/android/PortraitZip;->close()V

    return-void

    :catchall_2
    move-exception v0

    invoke-virtual {p1}, Lorg/love2d/android/PortraitZip;->close()V

    throw v0

    :cond_8
    iget-object p1, p0, Lorg/love2d/android/PortraitLauncher$16;->this$0:Lorg/love2d/android/PortraitLauncher;

    invoke-static {p1}, Lorg/love2d/android/PortraitLauncher;->access$3600(Lorg/love2d/android/PortraitLauncher;)Ljava/io/File;

    move-result-object p1

    invoke-static {p1}, Lorg/love2d/android/PortraitExternalStorage;->deleteTree(Ljava/io/File;)V

    new-instance p1, Ljava/io/File;

    iget-object v1, p0, Lorg/love2d/android/PortraitLauncher$16;->this$0:Lorg/love2d/android/PortraitLauncher;

    invoke-static {v1}, Lorg/love2d/android/PortraitLauncher;->access$3600(Lorg/love2d/android/PortraitLauncher;)Ljava/io/File;

    move-result-object v1

    iget-object v2, p0, Lorg/love2d/android/PortraitLauncher$16;->name:Ljava/lang/String;

    invoke-direct {p1, v1, v2}, Ljava/io/File;-><init>(Ljava/io/File;Ljava/lang/String;)V

    invoke-static {v0, p1}, Lorg/love2d/android/PortraitFiles;->write(Ljava/io/InputStream;Ljava/io/File;)V

    invoke-static {p1}, Lorg/love2d/android/PortraitLauncher;->access$3700(Ljava/io/File;)Lorg/love2d/android/PortraitLauncher$Source;

    move-result-object v0

    iput-object v0, p0, Lorg/love2d/android/PortraitLauncher$16;->source:Lorg/love2d/android/PortraitLauncher$Source;

    iget-object v1, p0, Lorg/love2d/android/PortraitLauncher$16;->this$0:Lorg/love2d/android/PortraitLauncher;

    invoke-static {v1, v0}, Lorg/love2d/android/PortraitLauncher;->access$3800(Lorg/love2d/android/PortraitLauncher;Lorg/love2d/android/PortraitLauncher$Source;)Z

    move-result v0

    if-eqz v0, :cond_9

    return-void

    :cond_9
    invoke-virtual {p1}, Ljava/io/File;->delete()Z

    new-instance p1, Lorg/love2d/android/PortraitInstaller$NotUsable;

    iget-object v0, p0, Lorg/love2d/android/PortraitLauncher$16;->source:Lorg/love2d/android/PortraitLauncher$Source;

    iget-object v0, v0, Lorg/love2d/android/PortraitLauncher$Source;->error:Ljava/lang/String;

    const/4 v1, 0x0

    invoke-direct {p1, v0, v1}, Lorg/love2d/android/PortraitInstaller$NotUsable;-><init>(Ljava/lang/String;Ljava/lang/String;)V

    throw p1
.end method
