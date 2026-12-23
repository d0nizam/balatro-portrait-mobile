.class final Lorg/love2d/android/PortraitInstaller$Game;
.super Ljava/lang/Object;

# interfaces
.implements Ljava/io/Closeable;

# annotations
.annotation system Ldalvik/annotation/EnclosingClass;
    value = Lorg/love2d/android/PortraitInstaller;
.end annotation

.annotation system Ldalvik/annotation/InnerClass;
    accessFlags = 0x18
    name = "Game"
.end annotation

# instance fields
.field private final inner:Ljava/io/File;

.field final mobile:Z

.field final prefix:Ljava/lang/String;

.field final version:Ljava/lang/String;

.field final zip:Lorg/love2d/android/PortraitZip;

# direct methods
.method constructor <init>(Ljava/io/File;Ljava/io/File;)V
    .locals 4
    .annotation system Ldalvik/annotation/Throws;
        value = {
            Ljava/io/IOException;
        }
    .end annotation

    invoke-direct {p0}, Ljava/lang/Object;-><init>()V

    const/4 v0, 0x0

    :try_start_0
    new-instance v1, Lorg/love2d/android/PortraitZip;

    invoke-direct {v1, p1}, Lorg/love2d/android/PortraitZip;-><init>(Ljava/io/File;)V
    :try_end_0
    .catch Ljava/io/IOException; {:try_start_0 .. :try_end_0} :catch_0

    const-string p1, "main.lua"

    invoke-virtual {v1, p1}, Lorg/love2d/android/PortraitZip;->has(Ljava/lang/String;)Z

    move-result v2

    if-nez v2, :cond_0

    const-string v2, "assets/main.lua"

    invoke-virtual {v1, v2}, Lorg/love2d/android/PortraitZip;->has(Ljava/lang/String;)Z

    move-result v2

    if-nez v2, :cond_0

    const-string v2, "assets/game.love"

    invoke-virtual {v1, v2}, Lorg/love2d/android/PortraitZip;->has(Ljava/lang/String;)Z

    move-result v3

    if-eqz v3, :cond_0

    :try_start_1
    invoke-virtual {v1, v2}, Lorg/love2d/android/PortraitZip;->open(Ljava/lang/String;)Ljava/io/InputStream;

    move-result-object v2

    invoke-static {v2, p2}, Lorg/love2d/android/PortraitFiles;->write(Ljava/io/InputStream;Ljava/io/File;)V
    :try_end_1
    .catchall {:try_start_1 .. :try_end_1} :catchall_0

    invoke-virtual {v1}, Lorg/love2d/android/PortraitZip;->close()V

    new-instance v1, Lorg/love2d/android/PortraitZip;

    invoke-direct {v1, p2}, Lorg/love2d/android/PortraitZip;-><init>(Ljava/io/File;)V

    goto :goto_0

    :catchall_0
    move-exception p1

    invoke-virtual {v1}, Lorg/love2d/android/PortraitZip;->close()V

    throw p1

    :cond_0
    move-object p2, v0

    :goto_0
    iput-object v1, p0, Lorg/love2d/android/PortraitInstaller$Game;->zip:Lorg/love2d/android/PortraitZip;

    iput-object p2, p0, Lorg/love2d/android/PortraitInstaller$Game;->inner:Ljava/io/File;

    invoke-virtual {v1, p1}, Lorg/love2d/android/PortraitZip;->has(Ljava/lang/String;)Z

    move-result p2

    if-eqz p2, :cond_1

    const-string p2, ""

    goto :goto_1

    :cond_1
    const-string p2, "assets/"

    :goto_1
    iput-object p2, p0, Lorg/love2d/android/PortraitInstaller$Game;->prefix:Ljava/lang/String;

    new-instance v2, Ljava/lang/StringBuilder;

    invoke-direct {v2}, Ljava/lang/StringBuilder;-><init>()V

    invoke-virtual {v2, p2}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    invoke-virtual {v2, p1}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    invoke-virtual {v2}, Ljava/lang/StringBuilder;->toString()Ljava/lang/String;

    move-result-object p1

    invoke-virtual {v1, p1}, Lorg/love2d/android/PortraitZip;->has(Ljava/lang/String;)Z

    move-result p1

    if-eqz p1, :cond_3

    new-instance p1, Ljava/lang/StringBuilder;

    invoke-direct {p1}, Ljava/lang/StringBuilder;-><init>()V

    invoke-virtual {p1, p2}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    const-string v2, "version.jkr"

    invoke-virtual {p1, v2}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    invoke-virtual {p1}, Ljava/lang/StringBuilder;->toString()Ljava/lang/String;

    move-result-object p1

    invoke-virtual {v1, p1}, Lorg/love2d/android/PortraitZip;->has(Ljava/lang/String;)Z

    move-result p1

    if-eqz p1, :cond_3

    new-instance p1, Ljava/lang/StringBuilder;

    invoke-direct {p1}, Ljava/lang/StringBuilder;-><init>()V

    invoke-virtual {p1, p2}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    const-string v3, "game.lua"

    invoke-virtual {p1, v3}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    invoke-virtual {p1}, Ljava/lang/StringBuilder;->toString()Ljava/lang/String;

    move-result-object p1

    invoke-virtual {v1, p1}, Lorg/love2d/android/PortraitZip;->has(Ljava/lang/String;)Z

    move-result p1

    if-eqz p1, :cond_3

    new-instance p1, Ljava/lang/String;

    new-instance v0, Ljava/lang/StringBuilder;

    invoke-direct {v0}, Ljava/lang/StringBuilder;-><init>()V

    invoke-virtual {v0, p2}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    invoke-virtual {v0, v2}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    invoke-virtual {v0}, Ljava/lang/StringBuilder;->toString()Ljava/lang/String;

    move-result-object p2

    invoke-virtual {v1, p2}, Lorg/love2d/android/PortraitZip;->read(Ljava/lang/String;)[B

    move-result-object p2

    const-string v0, "UTF-8"

    invoke-direct {p1, p2, v0}, Ljava/lang/String;-><init>([BLjava/lang/String;)V

    const-string p2, "\r\n"

    const-string v0, "\n"

    invoke-virtual {p1, p2, v0}, Ljava/lang/String;->replace(Ljava/lang/CharSequence;Ljava/lang/CharSequence;)Ljava/lang/String;

    move-result-object p1

    invoke-virtual {p1, v0}, Ljava/lang/String;->split(Ljava/lang/String;)[Ljava/lang/String;

    move-result-object p2

    array-length v0, p2

    const/4 v1, 0x1

    if-le v0, v1, :cond_2

    aget-object p2, p2, v1

    invoke-virtual {p2}, Ljava/lang/String;->trim()Ljava/lang/String;

    move-result-object p2

    goto :goto_2

    :cond_2
    const-string p2, "?"

    :goto_2
    iput-object p2, p0, Lorg/love2d/android/PortraitInstaller$Game;->version:Ljava/lang/String;

    const-string p2, "PROD_mobile"

    invoke-virtual {p1, p2}, Ljava/lang/String;->contains(Ljava/lang/CharSequence;)Z

    move-result p1

    iput-boolean p1, p0, Lorg/love2d/android/PortraitInstaller$Game;->mobile:Z

    return-void

    :cond_3
    invoke-virtual {p0}, Lorg/love2d/android/PortraitInstaller$Game;->close()V

    new-instance p1, Lorg/love2d/android/PortraitInstaller$NotUsable;

    const-string p2, "no game inside"

    invoke-direct {p1, p2, v0}, Lorg/love2d/android/PortraitInstaller$NotUsable;-><init>(Ljava/lang/String;Ljava/lang/String;)V

    throw p1

    :catch_0
    move-exception p1

    new-instance p2, Lorg/love2d/android/PortraitInstaller$NotUsable;

    invoke-virtual {p1}, Ljava/io/IOException;->getMessage()Ljava/lang/String;

    move-result-object p1

    invoke-direct {p2, p1, v0}, Lorg/love2d/android/PortraitInstaller$NotUsable;-><init>(Ljava/lang/String;Ljava/lang/String;)V

    throw p2
.end method

# virtual methods
.method public close()V
    .locals 1
    .annotation system Ldalvik/annotation/Throws;
        value = {
            Ljava/io/IOException;
        }
    .end annotation

    iget-object v0, p0, Lorg/love2d/android/PortraitInstaller$Game;->zip:Lorg/love2d/android/PortraitZip;

    invoke-virtual {v0}, Lorg/love2d/android/PortraitZip;->close()V

    iget-object v0, p0, Lorg/love2d/android/PortraitInstaller$Game;->inner:Ljava/io/File;

    if-eqz v0, :cond_0

    invoke-virtual {v0}, Ljava/io/File;->delete()Z

    :cond_0
    return-void
.end method
