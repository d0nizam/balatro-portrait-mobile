.class final Lorg/love2d/android/PortraitDiscord$Refused;
.super Ljava/io/IOException;

# annotations
.annotation system Ldalvik/annotation/EnclosingClass;
    value = Lorg/love2d/android/PortraitDiscord;
.end annotation

.annotation system Ldalvik/annotation/InnerClass;
    accessFlags = 0x18
    name = "Refused"
.end annotation

# direct methods
.method varargs constructor <init>(Lorg/love2d/android/PortraitText;[Ljava/lang/Object;)V
    .locals 0

    invoke-virtual {p1, p2}, Lorg/love2d/android/PortraitText;->get([Ljava/lang/Object;)Ljava/lang/String;

    move-result-object p1

    invoke-direct {p0, p1}, Ljava/io/IOException;-><init>(Ljava/lang/String;)V

    return-void
.end method
