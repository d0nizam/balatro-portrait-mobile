.class final Lorg/love2d/android/PortraitZip;
.super Ljava/lang/Object;

# interfaces
.implements Ljava/io/Closeable;

# annotations
.annotation system Ldalvik/annotation/MemberClasses;
    value = {
        Lorg/love2d/android/PortraitZip$Entry;,
        Lorg/love2d/android/PortraitZip$Part;
    }
.end annotation

# instance fields
.field private final entries:Ljava/util/Map;
    .annotation system Ldalvik/annotation/Signature;
        value = {
            "Ljava/util/Map<",
            "Ljava/lang/String;",
            "Lorg/love2d/android/PortraitZip$Entry;",
            ">;"
        }
    .end annotation
.end field

.field private final file:Ljava/io/RandomAccessFile;

.field private shift:J

# direct methods
.method constructor <init>(Ljava/io/File;)V
    .locals 2
    .annotation system Ldalvik/annotation/Throws;
        value = {
            Ljava/io/IOException;
        }
    .end annotation

    invoke-direct {p0}, Ljava/lang/Object;-><init>()V

    new-instance v0, Ljava/util/LinkedHashMap;

    invoke-direct {v0}, Ljava/util/LinkedHashMap;-><init>()V

    iput-object v0, p0, Lorg/love2d/android/PortraitZip;->entries:Ljava/util/Map;

    new-instance v0, Ljava/io/RandomAccessFile;

    const-string v1, "r"

    invoke-direct {v0, p1, v1}, Ljava/io/RandomAccessFile;-><init>(Ljava/io/File;Ljava/lang/String;)V

    iput-object v0, p0, Lorg/love2d/android/PortraitZip;->file:Ljava/io/RandomAccessFile;

    :try_start_0
    invoke-direct {p0}, Lorg/love2d/android/PortraitZip;->readDirectory()V
    :try_end_0
    .catch Ljava/io/IOException; {:try_start_0 .. :try_end_0} :catch_0

    return-void

    :catch_0
    move-exception p1

    iget-object v0, p0, Lorg/love2d/android/PortraitZip;->file:Ljava/io/RandomAccessFile;

    invoke-virtual {v0}, Ljava/io/RandomAccessFile;->close()V

    throw p1
.end method

.method static synthetic access$100(Lorg/love2d/android/PortraitZip;)Ljava/io/RandomAccessFile;
    .locals 0

    iget-object p0, p0, Lorg/love2d/android/PortraitZip;->file:Ljava/io/RandomAccessFile;

    return-object p0
.end method

.method private open(Lorg/love2d/android/PortraitZip$Entry;)Ljava/io/InputStream;
    .locals 11
    .annotation system Ldalvik/annotation/Throws;
        value = {
            Ljava/io/IOException;
        }
    .end annotation

    const/16 v0, 0x1e

    new-array v0, v0, [B

    iget-object v1, p0, Lorg/love2d/android/PortraitZip;->file:Ljava/io/RandomAccessFile;

    iget-wide v2, p1, Lorg/love2d/android/PortraitZip$Entry;->offset:J

    iget-wide v4, p0, Lorg/love2d/android/PortraitZip;->shift:J

    add-long/2addr v2, v4

    invoke-virtual {v1, v2, v3}, Ljava/io/RandomAccessFile;->seek(J)V

    iget-object v1, p0, Lorg/love2d/android/PortraitZip;->file:Ljava/io/RandomAccessFile;

    invoke-virtual {v1, v0}, Ljava/io/RandomAccessFile;->readFully([B)V

    const/4 v1, 0x0

    invoke-static {v0, v1}, Lorg/love2d/android/PortraitZip;->u32([BI)J

    move-result-wide v1

    const-wide/32 v3, 0x4034b50

    cmp-long v5, v1, v3

    if-nez v5, :cond_2

    iget-wide v1, p1, Lorg/love2d/android/PortraitZip$Entry;->offset:J

    iget-wide v3, p0, Lorg/love2d/android/PortraitZip;->shift:J

    add-long/2addr v1, v3

    const-wide/16 v3, 0x1e

    add-long/2addr v1, v3

    const/16 v3, 0x1a

    invoke-static {v0, v3}, Lorg/love2d/android/PortraitZip;->u16([BI)I

    move-result v3

    int-to-long v3, v3

    add-long/2addr v1, v3

    const/16 v3, 0x1c

    invoke-static {v0, v3}, Lorg/love2d/android/PortraitZip;->u16([BI)I

    move-result v0

    int-to-long v3, v0

    add-long v7, v1, v3

    new-instance v5, Lorg/love2d/android/PortraitZip$Part;

    iget-wide v9, p1, Lorg/love2d/android/PortraitZip$Entry;->packed:J

    move-object v6, p0

    invoke-direct/range {v5 .. v10}, Lorg/love2d/android/PortraitZip$Part;-><init>(Lorg/love2d/android/PortraitZip;JJ)V

    iget v0, p1, Lorg/love2d/android/PortraitZip$Entry;->method:I

    if-nez v0, :cond_0

    return-object v5

    :cond_0
    iget v0, p1, Lorg/love2d/android/PortraitZip$Entry;->method:I

    const/16 v1, 0x8

    if-ne v0, v1, :cond_1

    new-instance p1, Ljava/util/zip/InflaterInputStream;

    new-instance v0, Ljava/io/SequenceInputStream;

    new-instance v1, Ljava/io/ByteArrayInputStream;

    const/4 v2, 0x1

    new-array v3, v2, [B

    invoke-direct {v1, v3}, Ljava/io/ByteArrayInputStream;-><init>([B)V

    invoke-direct {v0, v5, v1}, Ljava/io/SequenceInputStream;-><init>(Ljava/io/InputStream;Ljava/io/InputStream;)V

    new-instance v1, Ljava/util/zip/Inflater;

    invoke-direct {v1, v2}, Ljava/util/zip/Inflater;-><init>(Z)V

    const/high16 v2, 0x10000

    invoke-direct {p1, v0, v1, v2}, Ljava/util/zip/InflaterInputStream;-><init>(Ljava/io/InputStream;Ljava/util/zip/Inflater;I)V

    return-object p1

    :cond_1
    new-instance v0, Ljava/io/IOException;

    new-instance v1, Ljava/lang/StringBuilder;

    const-string v2, "zip method "

    invoke-direct {v1, v2}, Ljava/lang/StringBuilder;-><init>(Ljava/lang/String;)V

    iget p1, p1, Lorg/love2d/android/PortraitZip$Entry;->method:I

    invoke-virtual {v1, p1}, Ljava/lang/StringBuilder;->append(I)Ljava/lang/StringBuilder;

    invoke-virtual {v1}, Ljava/lang/StringBuilder;->toString()Ljava/lang/String;

    move-result-object p1

    invoke-direct {v0, p1}, Ljava/io/IOException;-><init>(Ljava/lang/String;)V

    throw v0

    :cond_2
    new-instance p1, Ljava/io/IOException;

    const-string v0, "damaged zip"

    invoke-direct {p1, v0}, Ljava/io/IOException;-><init>(Ljava/lang/String;)V

    throw p1
.end method

.method private readDirectory()V
    .locals 12
    .annotation system Ldalvik/annotation/Throws;
        value = {
            Ljava/io/IOException;
        }
    .end annotation

    iget-object v0, p0, Lorg/love2d/android/PortraitZip;->file:Ljava/io/RandomAccessFile;

    invoke-virtual {v0}, Ljava/io/RandomAccessFile;->length()J

    move-result-wide v0

    const-wide/32 v2, 0x10015

    invoke-static {v0, v1, v2, v3}, Ljava/lang/Math;->min(JJ)J

    move-result-wide v2

    long-to-int v3, v2

    new-array v2, v3, [B

    iget-object v4, p0, Lorg/love2d/android/PortraitZip;->file:Ljava/io/RandomAccessFile;

    int-to-long v5, v3

    sub-long/2addr v0, v5

    invoke-virtual {v4, v0, v1}, Ljava/io/RandomAccessFile;->seek(J)V

    iget-object v4, p0, Lorg/love2d/android/PortraitZip;->file:Ljava/io/RandomAccessFile;

    invoke-virtual {v4, v2}, Ljava/io/RandomAccessFile;->readFully([B)V

    add-int/lit8 v3, v3, -0x16

    :goto_0
    if-ltz v3, :cond_0

    invoke-static {v2, v3}, Lorg/love2d/android/PortraitZip;->u32([BI)J

    move-result-wide v4

    const-wide/32 v6, 0x6054b50

    cmp-long v8, v4, v6

    if-eqz v8, :cond_0

    add-int/lit8 v3, v3, -0x1

    goto :goto_0

    :cond_0
    if-ltz v3, :cond_5

    add-int/lit8 v4, v3, 0xa

    invoke-static {v2, v4}, Lorg/love2d/android/PortraitZip;->u16([BI)I

    move-result v4

    add-int/lit8 v5, v3, 0xc

    invoke-static {v2, v5}, Lorg/love2d/android/PortraitZip;->u32([BI)J

    move-result-wide v5

    add-int/lit8 v7, v3, 0x10

    invoke-static {v2, v7}, Lorg/love2d/android/PortraitZip;->u32([BI)J

    move-result-wide v7

    int-to-long v2, v3

    add-long/2addr v0, v2

    sub-long/2addr v0, v5

    sub-long/2addr v0, v7

    iput-wide v0, p0, Lorg/love2d/android/PortraitZip;->shift:J

    const-wide/16 v2, 0x0

    const-string v9, "damaged zip"

    cmp-long v10, v0, v2

    if-ltz v10, :cond_4

    const-wide/32 v2, 0x7fffffff

    cmp-long v10, v5, v2

    if-gtz v10, :cond_4

    long-to-int v2, v5

    new-array v3, v2, [B

    iget-object v5, p0, Lorg/love2d/android/PortraitZip;->file:Ljava/io/RandomAccessFile;

    add-long/2addr v7, v0

    invoke-virtual {v5, v7, v8}, Ljava/io/RandomAccessFile;->seek(J)V

    iget-object v0, p0, Lorg/love2d/android/PortraitZip;->file:Ljava/io/RandomAccessFile;

    invoke-virtual {v0, v3}, Ljava/io/RandomAccessFile;->readFully([B)V

    const/4 v0, 0x0

    const/4 v1, 0x0

    :goto_1
    if-ge v0, v4, :cond_3

    add-int/lit8 v5, v1, 0x2e

    if-gt v5, v2, :cond_2

    invoke-static {v3, v1}, Lorg/love2d/android/PortraitZip;->u32([BI)J

    move-result-wide v6

    const-wide/32 v10, 0x2014b50    # 1.6619997E-316

    cmp-long v8, v6, v10

    if-nez v8, :cond_2

    new-instance v6, Lorg/love2d/android/PortraitZip$Entry;

    const/4 v7, 0x0

    invoke-direct {v6, v7}, Lorg/love2d/android/PortraitZip$Entry;-><init>(Lorg/love2d/android/PortraitZip$1;)V

    add-int/lit8 v7, v1, 0xa

    invoke-static {v3, v7}, Lorg/love2d/android/PortraitZip;->u16([BI)I

    move-result v7

    iput v7, v6, Lorg/love2d/android/PortraitZip$Entry;->method:I

    add-int/lit8 v7, v1, 0x10

    invoke-static {v3, v7}, Lorg/love2d/android/PortraitZip;->u32([BI)J

    move-result-wide v7

    iput-wide v7, v6, Lorg/love2d/android/PortraitZip$Entry;->crc:J

    add-int/lit8 v7, v1, 0x14

    invoke-static {v3, v7}, Lorg/love2d/android/PortraitZip;->u32([BI)J

    move-result-wide v7

    iput-wide v7, v6, Lorg/love2d/android/PortraitZip$Entry;->packed:J

    add-int/lit8 v7, v1, 0x18

    invoke-static {v3, v7}, Lorg/love2d/android/PortraitZip;->u32([BI)J

    move-result-wide v7

    iput-wide v7, v6, Lorg/love2d/android/PortraitZip$Entry;->size:J

    add-int/lit8 v7, v1, 0x2a

    invoke-static {v3, v7}, Lorg/love2d/android/PortraitZip;->u32([BI)J

    move-result-wide v7

    iput-wide v7, v6, Lorg/love2d/android/PortraitZip$Entry;->offset:J

    add-int/lit8 v7, v1, 0x1c

    invoke-static {v3, v7}, Lorg/love2d/android/PortraitZip;->u16([BI)I

    move-result v7

    new-instance v8, Ljava/lang/String;

    const-string v10, "UTF-8"

    invoke-direct {v8, v3, v5, v7, v10}, Ljava/lang/String;-><init>([BIILjava/lang/String;)V

    const/16 v5, 0x5c

    const/16 v10, 0x2f

    invoke-virtual {v8, v5, v10}, Ljava/lang/String;->replace(CC)Ljava/lang/String;

    move-result-object v5

    const-string v8, "/"

    invoke-virtual {v5, v8}, Ljava/lang/String;->endsWith(Ljava/lang/String;)Z

    move-result v8

    if-nez v8, :cond_1

    iget-object v8, p0, Lorg/love2d/android/PortraitZip;->entries:Ljava/util/Map;

    invoke-interface {v8, v5, v6}, Ljava/util/Map;->put(Ljava/lang/Object;Ljava/lang/Object;)Ljava/lang/Object;

    :cond_1
    add-int/lit8 v7, v7, 0x2e

    add-int/lit8 v5, v1, 0x1e

    invoke-static {v3, v5}, Lorg/love2d/android/PortraitZip;->u16([BI)I

    move-result v5

    add-int/2addr v7, v5

    add-int/lit8 v5, v1, 0x20

    invoke-static {v3, v5}, Lorg/love2d/android/PortraitZip;->u16([BI)I

    move-result v5

    add-int/2addr v7, v5

    add-int/2addr v1, v7

    add-int/lit8 v0, v0, 0x1

    goto :goto_1

    :cond_2
    new-instance v0, Ljava/io/IOException;

    invoke-direct {v0, v9}, Ljava/io/IOException;-><init>(Ljava/lang/String;)V

    throw v0

    :cond_3
    return-void

    :cond_4
    new-instance v0, Ljava/io/IOException;

    invoke-direct {v0, v9}, Ljava/io/IOException;-><init>(Ljava/lang/String;)V

    throw v0

    :cond_5
    new-instance v0, Ljava/io/IOException;

    const-string v1, "not a zip"

    invoke-direct {v0, v1}, Ljava/io/IOException;-><init>(Ljava/lang/String;)V

    throw v0
.end method

.method private static u16([BI)I
    .locals 1

    aget-byte v0, p0, p1

    and-int/lit16 v0, v0, 0xff

    add-int/lit8 p1, p1, 0x1

    aget-byte p0, p0, p1

    and-int/lit16 p0, p0, 0xff

    shl-int/lit8 p0, p0, 0x8

    or-int/2addr p0, v0

    return p0
.end method

.method private static u32([BI)J
    .locals 3

    invoke-static {p0, p1}, Lorg/love2d/android/PortraitZip;->u16([BI)I

    move-result v0

    int-to-long v0, v0

    add-int/lit8 p1, p1, 0x2

    invoke-static {p0, p1}, Lorg/love2d/android/PortraitZip;->u16([BI)I

    move-result p0

    int-to-long p0, p0

    const/16 v2, 0x10

    shl-long/2addr p0, v2

    or-long/2addr p0, v0

    const-wide v0, 0xffffffffL

    and-long/2addr p0, v0

    return-wide p0
.end method

# virtual methods
.method public close()V
    .locals 1
    .annotation system Ldalvik/annotation/Throws;
        value = {
            Ljava/io/IOException;
        }
    .end annotation

    iget-object v0, p0, Lorg/love2d/android/PortraitZip;->file:Ljava/io/RandomAccessFile;

    invoke-virtual {v0}, Ljava/io/RandomAccessFile;->close()V

    return-void
.end method

.method has(Ljava/lang/String;)Z
    .locals 1

    iget-object v0, p0, Lorg/love2d/android/PortraitZip;->entries:Ljava/util/Map;

    invoke-interface {v0, p1}, Ljava/util/Map;->containsKey(Ljava/lang/Object;)Z

    move-result p1

    return p1
.end method

.method names()Ljava/util/Set;
    .locals 1
    .annotation system Ldalvik/annotation/Signature;
        value = {
            "()",
            "Ljava/util/Set<",
            "Ljava/lang/String;",
            ">;"
        }
    .end annotation

    iget-object v0, p0, Lorg/love2d/android/PortraitZip;->entries:Ljava/util/Map;

    invoke-interface {v0}, Ljava/util/Map;->keySet()Ljava/util/Set;

    move-result-object v0

    return-object v0
.end method

.method open(Ljava/lang/String;)Ljava/io/InputStream;
    .locals 3
    .annotation system Ldalvik/annotation/Throws;
        value = {
            Ljava/io/IOException;
        }
    .end annotation

    iget-object v0, p0, Lorg/love2d/android/PortraitZip;->entries:Ljava/util/Map;

    invoke-interface {v0, p1}, Ljava/util/Map;->get(Ljava/lang/Object;)Ljava/lang/Object;

    move-result-object v0

    check-cast v0, Lorg/love2d/android/PortraitZip$Entry;

    if-eqz v0, :cond_0

    invoke-direct {p0, v0}, Lorg/love2d/android/PortraitZip;->open(Lorg/love2d/android/PortraitZip$Entry;)Ljava/io/InputStream;

    move-result-object p1

    return-object p1

    :cond_0
    new-instance v0, Ljava/io/IOException;

    new-instance v1, Ljava/lang/StringBuilder;

    const-string v2, "no "

    invoke-direct {v1, v2}, Ljava/lang/StringBuilder;-><init>(Ljava/lang/String;)V

    invoke-virtual {v1, p1}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    invoke-virtual {v1}, Ljava/lang/StringBuilder;->toString()Ljava/lang/String;

    move-result-object p1

    invoke-direct {v0, p1}, Ljava/io/IOException;-><init>(Ljava/lang/String;)V

    throw v0
.end method

.method read(Ljava/lang/String;)[B
    .locals 6
    .annotation system Ldalvik/annotation/Throws;
        value = {
            Ljava/io/IOException;
        }
    .end annotation

    iget-object v0, p0, Lorg/love2d/android/PortraitZip;->entries:Ljava/util/Map;

    invoke-interface {v0, p1}, Ljava/util/Map;->get(Ljava/lang/Object;)Ljava/lang/Object;

    move-result-object v0

    check-cast v0, Lorg/love2d/android/PortraitZip$Entry;

    if-eqz v0, :cond_4

    iget-wide v1, v0, Lorg/love2d/android/PortraitZip$Entry;->size:J

    const-wide/32 v3, 0x10000000

    cmp-long v5, v1, v3

    if-gtz v5, :cond_3

    iget-wide v1, v0, Lorg/love2d/android/PortraitZip$Entry;->size:J

    long-to-int v2, v1

    new-array v1, v2, [B

    invoke-direct {p0, v0}, Lorg/love2d/android/PortraitZip;->open(Lorg/love2d/android/PortraitZip$Entry;)Ljava/io/InputStream;

    move-result-object v3

    const/4 v4, 0x0

    :goto_0
    if-ge v4, v2, :cond_1

    sub-int v5, v2, v4

    invoke-virtual {v3, v1, v4, v5}, Ljava/io/InputStream;->read([BII)I

    move-result v5

    if-ltz v5, :cond_0

    add-int/2addr v4, v5

    goto :goto_0

    :cond_0
    new-instance v0, Ljava/io/EOFException;

    invoke-direct {v0, p1}, Ljava/io/EOFException;-><init>(Ljava/lang/String;)V

    throw v0

    :cond_1
    new-instance v2, Ljava/util/zip/CRC32;

    invoke-direct {v2}, Ljava/util/zip/CRC32;-><init>()V

    invoke-virtual {v2, v1}, Ljava/util/zip/CRC32;->update([B)V

    invoke-virtual {v2}, Ljava/util/zip/CRC32;->getValue()J

    move-result-wide v2

    iget-wide v4, v0, Lorg/love2d/android/PortraitZip$Entry;->crc:J

    cmp-long v0, v2, v4

    if-nez v0, :cond_2

    return-object v1

    :cond_2
    new-instance v0, Ljava/io/IOException;

    new-instance v1, Ljava/lang/StringBuilder;

    invoke-direct {v1}, Ljava/lang/StringBuilder;-><init>()V

    invoke-virtual {v1, p1}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    const-string p1, " is damaged"

    invoke-virtual {v1, p1}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    invoke-virtual {v1}, Ljava/lang/StringBuilder;->toString()Ljava/lang/String;

    move-result-object p1

    invoke-direct {v0, p1}, Ljava/io/IOException;-><init>(Ljava/lang/String;)V

    throw v0

    :cond_3
    new-instance v0, Ljava/io/IOException;

    new-instance v1, Ljava/lang/StringBuilder;

    invoke-direct {v1}, Ljava/lang/StringBuilder;-><init>()V

    invoke-virtual {v1, p1}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    const-string p1, " is too big"

    invoke-virtual {v1, p1}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    invoke-virtual {v1}, Ljava/lang/StringBuilder;->toString()Ljava/lang/String;

    move-result-object p1

    invoke-direct {v0, p1}, Ljava/io/IOException;-><init>(Ljava/lang/String;)V

    throw v0

    :cond_4
    new-instance v0, Ljava/io/IOException;

    new-instance v1, Ljava/lang/StringBuilder;

    const-string v2, "no "

    invoke-direct {v1, v2}, Ljava/lang/StringBuilder;-><init>(Ljava/lang/String;)V

    invoke-virtual {v1, p1}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    invoke-virtual {v1}, Ljava/lang/StringBuilder;->toString()Ljava/lang/String;

    move-result-object p1

    invoke-direct {v0, p1}, Ljava/io/IOException;-><init>(Ljava/lang/String;)V

    throw v0
.end method

.method size(Ljava/lang/String;)J
    .locals 2

    iget-object v0, p0, Lorg/love2d/android/PortraitZip;->entries:Ljava/util/Map;

    invoke-interface {v0, p1}, Ljava/util/Map;->get(Ljava/lang/Object;)Ljava/lang/Object;

    move-result-object p1

    check-cast p1, Lorg/love2d/android/PortraitZip$Entry;

    iget-wide v0, p1, Lorg/love2d/android/PortraitZip$Entry;->size:J

    return-wide v0
.end method
