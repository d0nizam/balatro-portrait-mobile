.class final Lorg/love2d/android/PortraitInstaller$NotUsable;
.super Ljava/io/IOException;

# annotations
.annotation system Ldalvik/annotation/EnclosingClass;
    value = Lorg/love2d/android/PortraitInstaller;
.end annotation

.annotation system Ldalvik/annotation/InnerClass;
    accessFlags = 0x18
    name = "NotUsable"
.end annotation

# instance fields
.field final version:Ljava/lang/String;

# direct methods
.method constructor <init>(Ljava/lang/String;Ljava/lang/String;)V
    .locals 0

    invoke-direct {p0, p1}, Ljava/io/IOException;-><init>(Ljava/lang/String;)V

    iput-object p2, p0, Lorg/love2d/android/PortraitInstaller$NotUsable;->version:Ljava/lang/String;

    return-void
.end method
