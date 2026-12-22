.class final Lorg/love2d/android/PortraitZip$Part;
.super Ljava/io/InputStream;

# annotations
.annotation system Ldalvik/annotation/EnclosingClass;
    value = Lorg/love2d/android/PortraitZip;
.end annotation

.annotation system Ldalvik/annotation/InnerClass;
    accessFlags = 0x12
    name = "Part"
.end annotation

# instance fields
.field private at:J

.field private left:J

.field final synthetic this$0:Lorg/love2d/android/PortraitZip;

# direct methods
.method constructor <init>(Lorg/love2d/android/PortraitZip;JJ)V
    .locals 0
    .annotation system Ldalvik/annotation/MethodParameters;
        accessFlags = {
            0x1010,
            0x0,
            0x0
        }
        names = {
            null,
            null,
            null
        }
    .end annotation

    iput-object p1, p0, Lorg/love2d/android/PortraitZip$Part;->this$0:Lorg/love2d/android/PortraitZip;

    invoke-direct {p0}, Ljava/io/InputStream;-><init>()V

    iput-wide p2, p0, Lorg/love2d/android/PortraitZip$Part;->at:J

    iput-wide p4, p0, Lorg/love2d/android/PortraitZip$Part;->left:J

    return-void
.end method

# virtual methods
.method public read()I
    .locals 3
    .annotation system Ldalvik/annotation/Throws;
        value = {
            Ljava/io/IOException;
        }
    .end annotation

    const/4 v0, 0x1

    new-array v1, v0, [B

    const/4 v2, 0x0

    invoke-virtual {p0, v1, v2, v0}, Lorg/love2d/android/PortraitZip$Part;->read([BII)I

    move-result v0

    if-gez v0, :cond_0

    const/4 v0, -0x1

    return v0

    :cond_0
    aget-byte v0, v1, v2

    and-int/lit16 v0, v0, 0xff

    return v0
.end method

.method public read([BII)I
    .locals 5
    .annotation system Ldalvik/annotation/Throws;
        value = {
            Ljava/io/IOException;
        }
    .end annotation

    iget-wide v0, p0, Lorg/love2d/android/PortraitZip$Part;->left:J

    const-wide/16 v2, 0x0

    cmp-long v4, v0, v2

    if-gtz v4, :cond_0

    const/4 p1, -0x1

    return p1

    :cond_0
    iget-object v0, p0, Lorg/love2d/android/PortraitZip$Part;->this$0:Lorg/love2d/android/PortraitZip;

    invoke-static {v0}, Lorg/love2d/android/PortraitZip;->access$100(Lorg/love2d/android/PortraitZip;)Ljava/io/RandomAccessFile;

    move-result-object v0

    iget-wide v1, p0, Lorg/love2d/android/PortraitZip$Part;->at:J

    invoke-virtual {v0, v1, v2}, Ljava/io/RandomAccessFile;->seek(J)V

    iget-object v0, p0, Lorg/love2d/android/PortraitZip$Part;->this$0:Lorg/love2d/android/PortraitZip;

    invoke-static {v0}, Lorg/love2d/android/PortraitZip;->access$100(Lorg/love2d/android/PortraitZip;)Ljava/io/RandomAccessFile;

    move-result-object v0

    int-to-long v1, p3

    iget-wide v3, p0, Lorg/love2d/android/PortraitZip$Part;->left:J

    invoke-static {v1, v2, v3, v4}, Ljava/lang/Math;->min(JJ)J

    move-result-wide v1

    long-to-int p3, v1

    invoke-virtual {v0, p1, p2, p3}, Ljava/io/RandomAccessFile;->read([BII)I

    move-result p1

    if-ltz p1, :cond_1

    iget-wide p2, p0, Lorg/love2d/android/PortraitZip$Part;->at:J

    int-to-long v0, p1

    add-long/2addr p2, v0

    iput-wide p2, p0, Lorg/love2d/android/PortraitZip$Part;->at:J

    iget-wide p2, p0, Lorg/love2d/android/PortraitZip$Part;->left:J

    sub-long/2addr p2, v0

    iput-wide p2, p0, Lorg/love2d/android/PortraitZip$Part;->left:J

    return p1

    :cond_1
    new-instance p1, Ljava/io/EOFException;

    invoke-direct {p1}, Ljava/io/EOFException;-><init>()V

    throw p1
.end method
