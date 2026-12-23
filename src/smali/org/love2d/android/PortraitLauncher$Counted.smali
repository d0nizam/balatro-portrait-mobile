.class final Lorg/love2d/android/PortraitLauncher$Counted;
.super Ljava/io/InputStream;

# annotations
.annotation system Ldalvik/annotation/EnclosingClass;
    value = Lorg/love2d/android/PortraitLauncher;
.end annotation

.annotation system Ldalvik/annotation/InnerClass;
    accessFlags = 0x1a
    name = "Counted"
.end annotation

# instance fields
.field private done:J

.field private final in:Ljava/io/InputStream;

.field private final progress:Lorg/love2d/android/PortraitInstaller$Progress;

.field private final size:J

# direct methods
.method constructor <init>(Ljava/io/InputStream;JLorg/love2d/android/PortraitInstaller$Progress;)V
    .locals 0

    invoke-direct {p0}, Ljava/io/InputStream;-><init>()V

    iput-object p1, p0, Lorg/love2d/android/PortraitLauncher$Counted;->in:Ljava/io/InputStream;

    iput-wide p2, p0, Lorg/love2d/android/PortraitLauncher$Counted;->size:J

    iput-object p4, p0, Lorg/love2d/android/PortraitLauncher$Counted;->progress:Lorg/love2d/android/PortraitInstaller$Progress;

    return-void
.end method

# virtual methods
.method public close()V
    .locals 1
    .annotation system Ldalvik/annotation/Throws;
        value = {
            Ljava/io/IOException;
        }
    .end annotation

    iget-object v0, p0, Lorg/love2d/android/PortraitLauncher$Counted;->in:Ljava/io/InputStream;

    invoke-virtual {v0}, Ljava/io/InputStream;->close()V

    return-void
.end method

.method public read()I
    .locals 1
    .annotation system Ldalvik/annotation/Throws;
        value = {
            Ljava/io/IOException;
        }
    .end annotation

    iget-object v0, p0, Lorg/love2d/android/PortraitLauncher$Counted;->in:Ljava/io/InputStream;

    invoke-virtual {v0}, Ljava/io/InputStream;->read()I

    move-result v0

    return v0
.end method

.method public read([BII)I
    .locals 5
    .annotation system Ldalvik/annotation/Throws;
        value = {
            Ljava/io/IOException;
        }
    .end annotation

    iget-object v0, p0, Lorg/love2d/android/PortraitLauncher$Counted;->in:Ljava/io/InputStream;

    invoke-virtual {v0, p1, p2, p3}, Ljava/io/InputStream;->read([BII)I

    move-result p1

    if-lez p1, :cond_0

    iget-wide p2, p0, Lorg/love2d/android/PortraitLauncher$Counted;->size:J

    const-wide/16 v0, 0x0

    cmp-long v2, p2, v0

    if-lez v2, :cond_0

    iget-wide v0, p0, Lorg/love2d/android/PortraitLauncher$Counted;->done:J

    int-to-long v2, p1

    add-long/2addr v0, v2

    iput-wide v0, p0, Lorg/love2d/android/PortraitLauncher$Counted;->done:J

    iget-object v2, p0, Lorg/love2d/android/PortraitLauncher$Counted;->progress:Lorg/love2d/android/PortraitInstaller$Progress;

    const-wide/16 v3, 0x64

    mul-long v0, v0, v3

    div-long/2addr v0, p2

    invoke-static {v3, v4, v0, v1}, Ljava/lang/Math;->min(JJ)J

    move-result-wide p2

    long-to-int p3, p2

    invoke-interface {v2, p3}, Lorg/love2d/android/PortraitInstaller$Progress;->at(I)V

    :cond_0
    return p1
.end method
