.class public Lorg/love2d/android/PortraitLauncher;
.super Landroid/app/Activity;

# annotations
.annotation system Ldalvik/annotation/MemberClasses;
    value = {
        Lorg/love2d/android/PortraitLauncher$Source;,
        Lorg/love2d/android/PortraitLauncher$Work;
    }
.end annotation

# static fields
.field private static final BACKGROUND:I

.field private static final BLUE:I

.field private static final CARD:I

.field private static final LINE:I

.field private static final MUTED:I

.field private static final PACKAGES:[Ljava/lang/String;

.field private static final PICK_DISCORD:I = 0x3

.field private static final PICK_GAME:I = 0x1

.field private static final PICK_SAVE:I = 0x2

.field private static final RED:I

.field private static final TEXT:I

# instance fields
.field private busy:Z

.field private chooseDiscord:Landroid/widget/TextView;

.field private chooseGame:Landroid/widget/TextView;

.field private chooseSave:Landroid/widget/TextView;

.field private chosen:Lorg/love2d/android/PortraitLauncher$Source;

.field private crt:Landroid/widget/Switch;

.field private discordAwaited:Z

.field private discordFound:Ljava/io/File;

.field private discordInside:Z

.field private discordSteps:Landroid/widget/TextView;

.field private discordText:Landroid/widget/TextView;

.field private enableDiscord:Landroid/widget/TextView;

.field private gameText:Landroid/widget/TextView;

.field private games:Landroid/widget/LinearLayout;

.field private final handler:Landroid/os/Handler;

.field private install:Landroid/widget/TextView;

.field private installer:Lorg/love2d/android/PortraitInstaller;

.field private final lookForDiscord:Ljava/lang/Runnable;

.field private message:Landroid/widget/TextView;

.field private openDiscord:Landroid/widget/TextView;

.field private play:Landroid/widget/TextView;

.field private progress:Landroid/widget/ProgressBar;

.field private readabletro:Landroid/widget/Switch;

.field private removeDiscord:Landroid/widget/TextView;

.field private saveChosen:Z

.field private saveText:Landroid/widget/TextView;

.field private settings:Ljava/util/Properties;

.field private sources:Ljava/util/List;
    .annotation system Ldalvik/annotation/Signature;
        value = {
            "Ljava/util/List<",
            "Lorg/love2d/android/PortraitLauncher$Source;",
            ">;"
        }
    .end annotation
.end field

.field private steamodded:Landroid/widget/Switch;

.field private waiting:Landroid/content/Intent;

.field private waitingFor:I

# direct methods
.method static constructor <clinit>()V
    .locals 3

    const-string v0, "com.playstack.balatro.android"

    const-string v1, "systems.shorty.lmm"

    filled-new-array {v0, v1}, [Ljava/lang/String;

    move-result-object v0

    sput-object v0, Lorg/love2d/android/PortraitLauncher;->PACKAGES:[Ljava/lang/String;

    const/16 v0, 0x24

    const/16 v1, 0x29

    const/16 v2, 0x1b

    invoke-static {v2, v0, v1}, Landroid/graphics/Color;->rgb(III)I

    move-result v0

    sput v0, Lorg/love2d/android/PortraitLauncher;->BACKGROUND:I

    const/16 v0, 0x34

    const/16 v1, 0x3b

    const/16 v2, 0x28

    invoke-static {v2, v0, v1}, Landroid/graphics/Color;->rgb(III)I

    move-result v0

    sput v0, Lorg/love2d/android/PortraitLauncher;->CARD:I

    const/16 v0, 0xf4

    const/16 v1, 0xf6

    const/16 v2, 0xf0

    invoke-static {v2, v0, v1}, Landroid/graphics/Color;->rgb(III)I

    move-result v0

    sput v0, Lorg/love2d/android/PortraitLauncher;->TEXT:I

    const/16 v0, 0xb8

    const/16 v1, 0xbf

    const/16 v2, 0xaa

    invoke-static {v2, v0, v1}, Landroid/graphics/Color;->rgb(III)I

    move-result v0

    sput v0, Lorg/love2d/android/PortraitLauncher;->MUTED:I

    const/16 v0, 0x49

    const/16 v1, 0x3e

    const/16 v2, 0xd6

    invoke-static {v2, v0, v1}, Landroid/graphics/Color;->rgb(III)I

    move-result v0

    sput v0, Lorg/love2d/android/PortraitLauncher;->RED:I

    const/16 v0, 0x7a

    const/16 v1, 0xbd

    const/16 v2, 0x1d

    invoke-static {v2, v0, v1}, Landroid/graphics/Color;->rgb(III)I

    move-result v0

    sput v0, Lorg/love2d/android/PortraitLauncher;->BLUE:I

    const/16 v0, 0x64

    const/16 v1, 0x6d

    const/16 v2, 0x54

    invoke-static {v2, v0, v1}, Landroid/graphics/Color;->rgb(III)I

    move-result v0

    sput v0, Lorg/love2d/android/PortraitLauncher;->LINE:I

    return-void
.end method

.method public constructor <init>()V
    .locals 2

    invoke-direct {p0}, Landroid/app/Activity;-><init>()V

    new-instance v0, Landroid/os/Handler;

    invoke-static {}, Landroid/os/Looper;->getMainLooper()Landroid/os/Looper;

    move-result-object v1

    invoke-direct {v0, v1}, Landroid/os/Handler;-><init>(Landroid/os/Looper;)V

    iput-object v0, p0, Lorg/love2d/android/PortraitLauncher;->handler:Landroid/os/Handler;

    new-instance v0, Ljava/util/ArrayList;

    invoke-direct {v0}, Ljava/util/ArrayList;-><init>()V

    iput-object v0, p0, Lorg/love2d/android/PortraitLauncher;->sources:Ljava/util/List;

    new-instance v0, Lorg/love2d/android/PortraitLauncher$14;

    invoke-direct {v0, p0}, Lorg/love2d/android/PortraitLauncher$14;-><init>(Lorg/love2d/android/PortraitLauncher;)V

    iput-object v0, p0, Lorg/love2d/android/PortraitLauncher;->lookForDiscord:Ljava/lang/Runnable;

    return-void
.end method

.method static synthetic access$000()[Ljava/lang/String;
    .locals 1

    sget-object v0, Lorg/love2d/android/PortraitLauncher;->PACKAGES:[Ljava/lang/String;

    return-object v0
.end method

.method static synthetic access$100(Lorg/love2d/android/PortraitLauncher;I)V
    .locals 0

    invoke-direct {p0, p1}, Lorg/love2d/android/PortraitLauncher;->pick(I)V

    return-void
.end method

.method static synthetic access$1000(Lorg/love2d/android/PortraitLauncher;)V
    .locals 0

    invoke-direct {p0}, Lorg/love2d/android/PortraitLauncher;->showSources()V

    return-void
.end method

.method static synthetic access$1100(Lorg/love2d/android/PortraitLauncher;)Landroid/widget/ProgressBar;
    .locals 0

    iget-object p0, p0, Lorg/love2d/android/PortraitLauncher;->progress:Landroid/widget/ProgressBar;

    return-object p0
.end method

.method static synthetic access$1200(Lorg/love2d/android/PortraitLauncher;)V
    .locals 0

    invoke-direct {p0}, Lorg/love2d/android/PortraitLauncher;->refresh()V

    return-void
.end method

.method static synthetic access$1300(Lorg/love2d/android/PortraitLauncher;)Landroid/content/Intent;
    .locals 0

    iget-object p0, p0, Lorg/love2d/android/PortraitLauncher;->waiting:Landroid/content/Intent;

    return-object p0
.end method

.method static synthetic access$1302(Lorg/love2d/android/PortraitLauncher;Landroid/content/Intent;)Landroid/content/Intent;
    .locals 0

    iput-object p1, p0, Lorg/love2d/android/PortraitLauncher;->waiting:Landroid/content/Intent;

    return-object p1
.end method

.method static synthetic access$1400(Lorg/love2d/android/PortraitLauncher;)I
    .locals 0

    iget p0, p0, Lorg/love2d/android/PortraitLauncher;->waitingFor:I

    return p0
.end method

.method static synthetic access$1500(Lorg/love2d/android/PortraitLauncher;Ljava/lang/String;)V
    .locals 0

    invoke-direct {p0, p1}, Lorg/love2d/android/PortraitLauncher;->show(Ljava/lang/String;)V

    return-void
.end method

.method static synthetic access$1600(Lorg/love2d/android/PortraitLauncher;)Landroid/os/Handler;
    .locals 0

    iget-object p0, p0, Lorg/love2d/android/PortraitLauncher;->handler:Landroid/os/Handler;

    return-object p0
.end method

.method static synthetic access$1800(Lorg/love2d/android/PortraitLauncher;)Ljava/util/List;
    .locals 0

    invoke-direct {p0}, Lorg/love2d/android/PortraitLauncher;->find()Ljava/util/List;

    move-result-object p0

    return-object p0
.end method

.method static synthetic access$1900(Lorg/love2d/android/PortraitLauncher;)Ljava/util/Properties;
    .locals 0

    iget-object p0, p0, Lorg/love2d/android/PortraitLauncher;->settings:Ljava/util/Properties;

    return-object p0
.end method

.method static synthetic access$200(Lorg/love2d/android/PortraitLauncher;)V
    .locals 0

    invoke-direct {p0}, Lorg/love2d/android/PortraitLauncher;->openDiscord()V

    return-void
.end method

.method static synthetic access$2000(Lorg/love2d/android/PortraitLauncher;)Ljava/util/List;
    .locals 0

    iget-object p0, p0, Lorg/love2d/android/PortraitLauncher;->sources:Ljava/util/List;

    return-object p0
.end method

.method static synthetic access$2002(Lorg/love2d/android/PortraitLauncher;Ljava/util/List;)Ljava/util/List;
    .locals 0

    iput-object p1, p0, Lorg/love2d/android/PortraitLauncher;->sources:Ljava/util/List;

    return-object p1
.end method

.method static synthetic access$2100(Lorg/love2d/android/PortraitLauncher;)Ljava/io/File;
    .locals 0

    invoke-direct {p0}, Lorg/love2d/android/PortraitLauncher;->inner()Ljava/io/File;

    move-result-object p0

    return-object p0
.end method

.method static synthetic access$2200(Landroid/content/Context;)Ljava/io/File;
    .locals 0

    invoke-static {p0}, Lorg/love2d/android/PortraitLauncher;->game(Landroid/content/Context;)Ljava/io/File;

    move-result-object p0

    return-object p0
.end method

.method static synthetic access$2300(Lorg/love2d/android/PortraitLauncher;)Lorg/love2d/android/PortraitInstaller;
    .locals 0

    iget-object p0, p0, Lorg/love2d/android/PortraitLauncher;->installer:Lorg/love2d/android/PortraitInstaller;

    return-object p0
.end method

.method static synthetic access$2400(Landroid/content/Context;)Ljava/io/File;
    .locals 0

    invoke-static {p0}, Lorg/love2d/android/PortraitLauncher;->home(Landroid/content/Context;)Ljava/io/File;

    move-result-object p0

    return-object p0
.end method

.method static synthetic access$2500(Lorg/love2d/android/PortraitLauncher;)V
    .locals 0
    .annotation system Ldalvik/annotation/Throws;
        value = {
            Ljava/io/IOException;
        }
    .end annotation

    invoke-direct {p0}, Lorg/love2d/android/PortraitLauncher;->importSave()V

    return-void
.end method

.method static synthetic access$2600(Lorg/love2d/android/PortraitLauncher;)Landroid/widget/Switch;
    .locals 0

    iget-object p0, p0, Lorg/love2d/android/PortraitLauncher;->readabletro:Landroid/widget/Switch;

    return-object p0
.end method

.method static synthetic access$2700(Lorg/love2d/android/PortraitLauncher;)Landroid/widget/Switch;
    .locals 0

    iget-object p0, p0, Lorg/love2d/android/PortraitLauncher;->crt:Landroid/widget/Switch;

    return-object p0
.end method

.method static synthetic access$2800(Lorg/love2d/android/PortraitLauncher;)V
    .locals 0
    .annotation system Ldalvik/annotation/Throws;
        value = {
            Ljava/io/IOException;
        }
    .end annotation

    invoke-direct {p0}, Lorg/love2d/android/PortraitLauncher;->store()V

    return-void
.end method

.method static synthetic access$2900(Lorg/love2d/android/PortraitLauncher;)V
    .locals 0

    invoke-direct {p0}, Lorg/love2d/android/PortraitLauncher;->open()V

    return-void
.end method

.method static synthetic access$300(Lorg/love2d/android/PortraitLauncher;)Ljava/io/File;
    .locals 0

    iget-object p0, p0, Lorg/love2d/android/PortraitLauncher;->discordFound:Ljava/io/File;

    return-object p0
.end method

.method static synthetic access$3000(Lorg/love2d/android/PortraitLauncher;Ljava/lang/Exception;Lorg/love2d/android/PortraitLauncher$Source;)V
    .locals 0

    invoke-direct {p0, p1, p2}, Lorg/love2d/android/PortraitLauncher;->failed(Ljava/lang/Exception;Lorg/love2d/android/PortraitLauncher$Source;)V

    return-void
.end method

.method static synthetic access$302(Lorg/love2d/android/PortraitLauncher;Ljava/io/File;)Ljava/io/File;
    .locals 0

    iput-object p1, p0, Lorg/love2d/android/PortraitLauncher;->discordFound:Ljava/io/File;

    return-object p1
.end method

.method static synthetic access$3100(Lorg/love2d/android/PortraitLauncher;)Z
    .locals 0

    iget-boolean p0, p0, Lorg/love2d/android/PortraitLauncher;->discordAwaited:Z

    return p0
.end method

.method static synthetic access$3102(Lorg/love2d/android/PortraitLauncher;Z)Z
    .locals 0

    iput-boolean p1, p0, Lorg/love2d/android/PortraitLauncher;->discordAwaited:Z

    return p1
.end method

.method static synthetic access$3200(Lorg/love2d/android/PortraitLauncher;)Landroid/widget/TextView;
    .locals 0

    iget-object p0, p0, Lorg/love2d/android/PortraitLauncher;->enableDiscord:Landroid/widget/TextView;

    return-object p0
.end method

.method static synthetic access$3300(Lorg/love2d/android/PortraitLauncher;[Ljava/io/File;Ljava/io/File;)V
    .locals 0
    .annotation system Ldalvik/annotation/Throws;
        value = {
            Ljava/lang/Exception;
        }
    .end annotation

    invoke-direct {p0, p1, p2}, Lorg/love2d/android/PortraitLauncher;->dex([Ljava/io/File;Ljava/io/File;)V

    return-void
.end method

.method static synthetic access$3400(Lorg/love2d/android/PortraitLauncher;Ljava/io/File;Lorg/love2d/android/PortraitInstaller$Progress;)V
    .locals 0
    .annotation system Ldalvik/annotation/Throws;
        value = {
            Ljava/lang/Exception;
        }
    .end annotation

    invoke-direct {p0, p1, p2}, Lorg/love2d/android/PortraitLauncher;->discord(Ljava/io/File;Lorg/love2d/android/PortraitInstaller$Progress;)V

    return-void
.end method

.method static synthetic access$3500(Lorg/love2d/android/PortraitLauncher;)Ljava/io/File;
    .locals 0

    invoke-direct {p0}, Lorg/love2d/android/PortraitLauncher;->saveFile()Ljava/io/File;

    move-result-object p0

    return-object p0
.end method

.method static synthetic access$3600(Lorg/love2d/android/PortraitLauncher;)Ljava/io/File;
    .locals 0

    invoke-direct {p0}, Lorg/love2d/android/PortraitLauncher;->pickedFolder()Ljava/io/File;

    move-result-object p0

    return-object p0
.end method

.method static synthetic access$3700(Ljava/io/File;)Lorg/love2d/android/PortraitLauncher$Source;
    .locals 0

    invoke-static {p0}, Lorg/love2d/android/PortraitLauncher;->fromFile(Ljava/io/File;)Lorg/love2d/android/PortraitLauncher$Source;

    move-result-object p0

    return-object p0
.end method

.method static synthetic access$3800(Lorg/love2d/android/PortraitLauncher;Lorg/love2d/android/PortraitLauncher$Source;)Z
    .locals 0

    invoke-direct {p0, p1}, Lorg/love2d/android/PortraitLauncher;->check(Lorg/love2d/android/PortraitLauncher$Source;)Z

    move-result p0

    return p0
.end method

.method static synthetic access$3900(Lorg/love2d/android/PortraitLauncher;)Z
    .locals 0

    iget-boolean p0, p0, Lorg/love2d/android/PortraitLauncher;->saveChosen:Z

    return p0
.end method

.method static synthetic access$3902(Lorg/love2d/android/PortraitLauncher;Z)Z
    .locals 0

    iput-boolean p1, p0, Lorg/love2d/android/PortraitLauncher;->saveChosen:Z

    return p1
.end method

.method static synthetic access$400(Lorg/love2d/android/PortraitLauncher;ILandroid/content/Intent;)V
    .locals 0

    invoke-direct {p0, p1, p2}, Lorg/love2d/android/PortraitLauncher;->take(ILandroid/content/Intent;)V

    return-void
.end method

.method static synthetic access$4000(Lorg/love2d/android/PortraitLauncher;)Landroid/widget/TextView;
    .locals 0

    iget-object p0, p0, Lorg/love2d/android/PortraitLauncher;->saveText:Landroid/widget/TextView;

    return-object p0
.end method

.method static synthetic access$4100(Lorg/love2d/android/PortraitLauncher;Z)V
    .locals 0

    invoke-direct {p0, p1}, Lorg/love2d/android/PortraitLauncher;->look(Z)V

    return-void
.end method

.method static synthetic access$500(Lorg/love2d/android/PortraitLauncher;)V
    .locals 0

    invoke-direct {p0}, Lorg/love2d/android/PortraitLauncher;->removeDiscord()V

    return-void
.end method

.method static synthetic access$600(Lorg/love2d/android/PortraitLauncher;Z)V
    .locals 0

    invoke-direct {p0, p1}, Lorg/love2d/android/PortraitLauncher;->install(Z)V

    return-void
.end method

.method static synthetic access$700(Lorg/love2d/android/PortraitLauncher;)V
    .locals 0

    invoke-direct {p0}, Lorg/love2d/android/PortraitLauncher;->play()V

    return-void
.end method

.method static synthetic access$800(Lorg/love2d/android/PortraitLauncher;)Z
    .locals 0

    iget-boolean p0, p0, Lorg/love2d/android/PortraitLauncher;->busy:Z

    return p0
.end method

.method static synthetic access$802(Lorg/love2d/android/PortraitLauncher;Z)Z
    .locals 0

    iput-boolean p1, p0, Lorg/love2d/android/PortraitLauncher;->busy:Z

    return p1
.end method

.method static synthetic access$900(Lorg/love2d/android/PortraitLauncher;)Lorg/love2d/android/PortraitLauncher$Source;
    .locals 0

    iget-object p0, p0, Lorg/love2d/android/PortraitLauncher;->chosen:Lorg/love2d/android/PortraitLauncher$Source;

    return-object p0
.end method

.method static synthetic access$902(Lorg/love2d/android/PortraitLauncher;Lorg/love2d/android/PortraitLauncher$Source;)Lorg/love2d/android/PortraitLauncher$Source;
    .locals 0

    iput-object p1, p0, Lorg/love2d/android/PortraitLauncher;->chosen:Lorg/love2d/android/PortraitLauncher$Source;

    return-object p1
.end method

.method private button(Lorg/love2d/android/PortraitText;ILandroid/view/View$OnClickListener;)Landroid/widget/TextView;
    .locals 3

    const/4 v0, 0x0

    new-array v0, v0, [Ljava/lang/Object;

    invoke-virtual {p1, v0}, Lorg/love2d/android/PortraitText;->get([Ljava/lang/Object;)Ljava/lang/String;

    move-result-object p1

    const/4 v0, -0x1

    const/16 v1, 0x11

    invoke-direct {p0, p1, v1, v0}, Lorg/love2d/android/PortraitLauncher;->label(Ljava/lang/String;II)Landroid/widget/TextView;

    move-result-object p1

    invoke-virtual {p1, v1}, Landroid/widget/TextView;->setGravity(I)V

    sget v0, Lorg/love2d/android/PortraitLauncher;->CARD:I

    if-ne p2, v0, :cond_0

    const/high16 v1, 0x42400000    # 48.0f

    goto :goto_0

    :cond_0
    const/high16 v1, 0x42680000    # 58.0f

    :goto_0
    invoke-direct {p0, v1}, Lorg/love2d/android/PortraitLauncher;->dp(F)I

    move-result v1

    invoke-virtual {p1, v1}, Landroid/widget/TextView;->setMinHeight(I)V

    sget-object v1, Landroid/graphics/Typeface;->DEFAULT_BOLD:Landroid/graphics/Typeface;

    invoke-virtual {p1, v1}, Landroid/widget/TextView;->setTypeface(Landroid/graphics/Typeface;)V

    new-instance v1, Landroid/graphics/drawable/GradientDrawable;

    invoke-direct {v1}, Landroid/graphics/drawable/GradientDrawable;-><init>()V

    invoke-virtual {v1, p2}, Landroid/graphics/drawable/GradientDrawable;->setColor(I)V

    const/high16 v2, 0x41400000    # 12.0f

    invoke-direct {p0, v2}, Lorg/love2d/android/PortraitLauncher;->dp(F)I

    move-result v2

    int-to-float v2, v2

    invoke-virtual {v1, v2}, Landroid/graphics/drawable/GradientDrawable;->setCornerRadius(F)V

    if-ne p2, v0, :cond_1

    const/high16 p2, 0x3fc00000    # 1.5f

    invoke-direct {p0, p2}, Lorg/love2d/android/PortraitLauncher;->dp(F)I

    move-result p2

    sget v0, Lorg/love2d/android/PortraitLauncher;->LINE:I

    invoke-virtual {v1, p2, v0}, Landroid/graphics/drawable/GradientDrawable;->setStroke(II)V

    :cond_1
    new-instance p2, Landroid/graphics/drawable/RippleDrawable;

    const/16 v0, 0x3c

    const/16 v2, 0xff

    invoke-static {v0, v2, v2, v2}, Landroid/graphics/Color;->argb(IIII)I

    move-result v0

    invoke-static {v0}, Landroid/content/res/ColorStateList;->valueOf(I)Landroid/content/res/ColorStateList;

    move-result-object v0

    const/4 v2, 0x0

    invoke-direct {p2, v0, v1, v2}, Landroid/graphics/drawable/RippleDrawable;-><init>(Landroid/content/res/ColorStateList;Landroid/graphics/drawable/Drawable;Landroid/graphics/drawable/Drawable;)V

    invoke-virtual {p1, p2}, Landroid/widget/TextView;->setBackground(Landroid/graphics/drawable/Drawable;)V

    const/4 p2, 0x1

    invoke-virtual {p1, p2}, Landroid/widget/TextView;->setFocusable(Z)V

    invoke-virtual {p1, p3}, Landroid/widget/TextView;->setOnClickListener(Landroid/view/View$OnClickListener;)V

    return-object p1
.end method

.method private card(Landroid/widget/LinearLayout;Lorg/love2d/android/PortraitText;)Landroid/widget/LinearLayout;
    .locals 5

    invoke-direct {p0}, Lorg/love2d/android/PortraitLauncher;->column()Landroid/widget/LinearLayout;

    move-result-object v0

    new-instance v1, Landroid/graphics/drawable/GradientDrawable;

    invoke-direct {v1}, Landroid/graphics/drawable/GradientDrawable;-><init>()V

    sget v2, Lorg/love2d/android/PortraitLauncher;->CARD:I

    invoke-virtual {v1, v2}, Landroid/graphics/drawable/GradientDrawable;->setColor(I)V

    const/high16 v2, 0x41600000    # 14.0f

    invoke-direct {p0, v2}, Lorg/love2d/android/PortraitLauncher;->dp(F)I

    move-result v3

    int-to-float v3, v3

    invoke-virtual {v1, v3}, Landroid/graphics/drawable/GradientDrawable;->setCornerRadius(F)V

    invoke-virtual {v0, v1}, Landroid/widget/LinearLayout;->setBackground(Landroid/graphics/drawable/Drawable;)V

    const/high16 v1, 0x41800000    # 16.0f

    invoke-direct {p0, v1}, Lorg/love2d/android/PortraitLauncher;->dp(F)I

    move-result v3

    invoke-direct {p0, v2}, Lorg/love2d/android/PortraitLauncher;->dp(F)I

    move-result v2

    invoke-direct {p0, v1}, Lorg/love2d/android/PortraitLauncher;->dp(F)I

    move-result v4

    invoke-direct {p0, v1}, Lorg/love2d/android/PortraitLauncher;->dp(F)I

    move-result v1

    invoke-virtual {v0, v3, v2, v4, v1}, Landroid/widget/LinearLayout;->setPadding(IIII)V

    const/4 v1, 0x0

    new-array v2, v1, [Ljava/lang/Object;

    invoke-virtual {p2, v2}, Lorg/love2d/android/PortraitText;->get([Ljava/lang/Object;)Ljava/lang/String;

    move-result-object p2

    const/16 v2, 0xe

    sget v3, Lorg/love2d/android/PortraitLauncher;->MUTED:I

    invoke-direct {p0, p2, v2, v3}, Lorg/love2d/android/PortraitLauncher;->label(Ljava/lang/String;II)Landroid/widget/TextView;

    move-result-object p2

    const/high16 v2, 0x40c00000    # 6.0f

    invoke-direct {p0, v2}, Lorg/love2d/android/PortraitLauncher;->dp(F)I

    move-result v2

    invoke-virtual {p2, v1, v1, v1, v2}, Landroid/widget/TextView;->setPadding(IIII)V

    invoke-virtual {v0, p2}, Landroid/widget/LinearLayout;->addView(Landroid/view/View;)V

    const/16 p2, 0x10

    invoke-direct {p0, p2}, Lorg/love2d/android/PortraitLauncher;->spaced(I)Landroid/widget/LinearLayout$LayoutParams;

    move-result-object p2

    invoke-virtual {p1, v0, p2}, Landroid/widget/LinearLayout;->addView(Landroid/view/View;Landroid/view/ViewGroup$LayoutParams;)V

    return-object v0
.end method

.method private check(Lorg/love2d/android/PortraitLauncher$Source;)Z
    .locals 3

    :try_start_0
    new-instance v0, Lorg/love2d/android/PortraitInstaller$Game;

    iget-object v1, p1, Lorg/love2d/android/PortraitLauncher$Source;->file:Ljava/io/File;

    invoke-direct {p0}, Lorg/love2d/android/PortraitLauncher;->inner()Ljava/io/File;

    move-result-object v2

    invoke-direct {v0, v1, v2}, Lorg/love2d/android/PortraitInstaller$Game;-><init>(Ljava/io/File;Ljava/io/File;)V
    :try_end_0
    .catch Ljava/io/IOException; {:try_start_0 .. :try_end_0} :catch_0

    :try_start_1
    iget-object v1, v0, Lorg/love2d/android/PortraitInstaller$Game;->version:Ljava/lang/String;

    iput-object v1, p1, Lorg/love2d/android/PortraitLauncher$Source;->version:Ljava/lang/String;
    :try_end_1
    .catchall {:try_start_1 .. :try_end_1} :catchall_0

    :try_start_2
    invoke-virtual {v0}, Lorg/love2d/android/PortraitInstaller$Game;->close()V

    const/4 p1, 0x1

    return p1

    :catchall_0
    move-exception v1

    invoke-virtual {v0}, Lorg/love2d/android/PortraitInstaller$Game;->close()V

    throw v1
    :try_end_2
    .catch Ljava/io/IOException; {:try_start_2 .. :try_end_2} :catch_0

    :catch_0
    move-exception v0

    invoke-virtual {v0}, Ljava/io/IOException;->getMessage()Ljava/lang/String;

    move-result-object v0

    iput-object v0, p1, Lorg/love2d/android/PortraitLauncher$Source;->error:Ljava/lang/String;

    const/4 p1, 0x0

    return p1
.end method

.method private column()Landroid/widget/LinearLayout;
    .locals 2

    new-instance v0, Landroid/widget/LinearLayout;

    invoke-direct {v0, p0}, Landroid/widget/LinearLayout;-><init>(Landroid/content/Context;)V

    const/4 v1, 0x1

    invoke-virtual {v0, v1}, Landroid/widget/LinearLayout;->setOrientation(I)V

    return-object v0
.end method

.method private dex([Ljava/io/File;Ljava/io/File;)V
    .locals 10
    .annotation system Ldalvik/annotation/Throws;
        value = {
            Ljava/lang/Exception;
        }
    .end annotation

    const-string v0, "cannot protect "

    new-instance v1, Ljava/io/File;

    invoke-static {p0}, Lorg/love2d/android/PortraitLauncher;->home(Landroid/content/Context;)Ljava/io/File;

    move-result-object v2

    const-string v3, "dexer.jar"

    invoke-direct {v1, v2, v3}, Ljava/io/File;-><init>(Ljava/io/File;Ljava/lang/String;)V

    :try_start_0
    invoke-virtual {p0}, Lorg/love2d/android/PortraitLauncher;->getAssets()Landroid/content/res/AssetManager;

    move-result-object v2

    const-string v3, "portrait/dexer.jar"

    invoke-virtual {v2, v3}, Landroid/content/res/AssetManager;->open(Ljava/lang/String;)Ljava/io/InputStream;

    move-result-object v2

    invoke-static {v2, v1}, Lorg/love2d/android/PortraitFiles;->write(Ljava/io/InputStream;Ljava/io/File;)V

    invoke-virtual {v1}, Ljava/io/File;->setReadOnly()Z

    move-result v2

    if-eqz v2, :cond_0

    new-instance v0, Ldalvik/system/DexClassLoader;

    invoke-virtual {v1}, Ljava/io/File;->getPath()Ljava/lang/String;

    move-result-object v2

    invoke-virtual {p0}, Lorg/love2d/android/PortraitLauncher;->getClassLoader()Ljava/lang/ClassLoader;

    move-result-object v3

    invoke-virtual {v3}, Ljava/lang/ClassLoader;->getParent()Ljava/lang/ClassLoader;

    move-result-object v3

    const/4 v4, 0x0

    invoke-direct {v0, v2, v4, v4, v3}, Ldalvik/system/DexClassLoader;-><init>(Ljava/lang/String;Ljava/lang/String;Ljava/lang/String;Ljava/lang/ClassLoader;)V

    const-string v2, "org.love2d.android.PortraitDexer"

    invoke-virtual {v0, v2}, Ldalvik/system/DexClassLoader;->loadClass(Ljava/lang/String;)Ljava/lang/Class;

    move-result-object v0

    const-string v2, "run"

    const/4 v3, 0x3

    new-array v5, v3, [Ljava/lang/Class;

    const-class v6, [Ljava/io/File;

    const/4 v7, 0x0

    aput-object v6, v5, v7

    const-class v6, Ljava/io/File;

    const/4 v8, 0x1

    aput-object v6, v5, v8

    sget-object v6, Ljava/lang/Integer;->TYPE:Ljava/lang/Class;

    const/4 v9, 0x2

    aput-object v6, v5, v9

    invoke-virtual {v0, v2, v5}, Ljava/lang/Class;->getMethod(Ljava/lang/String;[Ljava/lang/Class;)Ljava/lang/reflect/Method;

    move-result-object v0

    const/16 v2, 0x1d

    invoke-static {v2}, Ljava/lang/Integer;->valueOf(I)Ljava/lang/Integer;

    move-result-object v2

    new-array v3, v3, [Ljava/lang/Object;

    aput-object p1, v3, v7

    aput-object p2, v3, v8

    aput-object v2, v3, v9

    invoke-virtual {v0, v4, v3}, Ljava/lang/reflect/Method;->invoke(Ljava/lang/Object;[Ljava/lang/Object;)Ljava/lang/Object;
    :try_end_0
    .catch Ljava/lang/reflect/InvocationTargetException; {:try_start_0 .. :try_end_0} :catch_0
    .catchall {:try_start_0 .. :try_end_0} :catchall_0

    invoke-virtual {v1}, Ljava/io/File;->delete()Z

    return-void

    :cond_0
    :try_start_1
    new-instance p1, Ljava/io/IOException;

    new-instance p2, Ljava/lang/StringBuilder;

    invoke-direct {p2, v0}, Ljava/lang/StringBuilder;-><init>(Ljava/lang/String;)V

    invoke-virtual {p2, v1}, Ljava/lang/StringBuilder;->append(Ljava/lang/Object;)Ljava/lang/StringBuilder;

    invoke-virtual {p2}, Ljava/lang/StringBuilder;->toString()Ljava/lang/String;

    move-result-object p2

    invoke-direct {p1, p2}, Ljava/io/IOException;-><init>(Ljava/lang/String;)V

    throw p1
    :try_end_1
    .catch Ljava/lang/reflect/InvocationTargetException; {:try_start_1 .. :try_end_1} :catch_0
    .catchall {:try_start_1 .. :try_end_1} :catchall_0

    :catchall_0
    move-exception p1

    goto :goto_0

    :catch_0
    move-exception p1

    :try_start_2
    new-instance p2, Ljava/io/IOException;

    invoke-virtual {p1}, Ljava/lang/reflect/InvocationTargetException;->getCause()Ljava/lang/Throwable;

    move-result-object v0

    invoke-static {v0}, Ljava/lang/String;->valueOf(Ljava/lang/Object;)Ljava/lang/String;

    move-result-object v0

    invoke-direct {p2, v0, p1}, Ljava/io/IOException;-><init>(Ljava/lang/String;Ljava/lang/Throwable;)V

    throw p2
    :try_end_2
    .catchall {:try_start_2 .. :try_end_2} :catchall_0

    :goto_0
    invoke-virtual {v1}, Ljava/io/File;->delete()Z

    throw p1
.end method

.method private discord(Ljava/io/File;Lorg/love2d/android/PortraitInstaller$Progress;)V
    .locals 3
    .annotation system Ldalvik/annotation/Throws;
        value = {
            Ljava/lang/Exception;
        }
    .end annotation

    invoke-virtual {p0}, Lorg/love2d/android/PortraitLauncher;->getFilesDir()Ljava/io/File;

    move-result-object v0

    invoke-static {}, Landroid/os/Process;->is64Bit()Z

    move-result v1

    if-eqz v1, :cond_0

    const-string v1, "arm64-v8a"

    goto :goto_0

    :cond_0
    const-string v1, "armeabi-v7a"

    :goto_0
    new-instance v2, Lorg/love2d/android/PortraitLauncher$15;

    invoke-direct {v2, p0}, Lorg/love2d/android/PortraitLauncher$15;-><init>(Lorg/love2d/android/PortraitLauncher;)V

    invoke-static {p1, v0, v1, v2, p2}, Lorg/love2d/android/PortraitDiscord;->install(Ljava/io/File;Ljava/io/File;Ljava/lang/String;Lorg/love2d/android/PortraitDiscord$Dexer;Lorg/love2d/android/PortraitInstaller$Progress;)V

    return-void
.end method

.method private dp(F)I
    .locals 1

    invoke-virtual {p0}, Lorg/love2d/android/PortraitLauncher;->getResources()Landroid/content/res/Resources;

    move-result-object v0

    invoke-virtual {v0}, Landroid/content/res/Resources;->getDisplayMetrics()Landroid/util/DisplayMetrics;

    move-result-object v0

    iget v0, v0, Landroid/util/DisplayMetrics;->density:F

    mul-float p1, p1, v0

    invoke-static {p1}, Ljava/lang/Math;->round(F)I

    move-result p1

    return p1
.end method

.method private failed(Ljava/lang/Exception;Lorg/love2d/android/PortraitLauncher$Source;)V
    .locals 7

    instance-of v0, p1, Lorg/love2d/android/PortraitInstaller$NotUsable;

    if-eqz v0, :cond_0

    move-object v0, p1

    check-cast v0, Lorg/love2d/android/PortraitInstaller$NotUsable;

    iget-object v0, v0, Lorg/love2d/android/PortraitInstaller$NotUsable;->version:Ljava/lang/String;

    goto :goto_0

    :cond_0
    const/4 v0, 0x0

    :goto_0
    sget-object v1, Lorg/love2d/android/PortraitText;->FAILED:Lorg/love2d/android/PortraitText;

    invoke-virtual {p1}, Ljava/lang/Exception;->getMessage()Ljava/lang/String;

    move-result-object p1

    const/4 v2, 0x1

    new-array v3, v2, [Ljava/lang/Object;

    const/4 v4, 0x0

    aput-object p1, v3, v4

    invoke-virtual {v1, v3}, Lorg/love2d/android/PortraitText;->get([Ljava/lang/Object;)Ljava/lang/String;

    move-result-object p1

    if-eqz v0, :cond_3

    :try_start_0
    iget-object v1, p0, Lorg/love2d/android/PortraitLauncher;->installer:Lorg/love2d/android/PortraitInstaller;

    invoke-virtual {v1, v0}, Lorg/love2d/android/PortraitInstaller;->isTested(Ljava/lang/String;)Z

    move-result v1

    if-nez v1, :cond_3

    new-instance v1, Ljava/lang/StringBuilder;

    invoke-direct {v1}, Ljava/lang/StringBuilder;-><init>()V

    iget-object v3, p0, Lorg/love2d/android/PortraitLauncher;->installer:Lorg/love2d/android/PortraitInstaller;

    const-string v5, "tested.txt"

    invoke-virtual {v3, v5}, Lorg/love2d/android/PortraitInstaller;->lines(Ljava/lang/String;)Ljava/util/List;

    move-result-object v3

    invoke-interface {v3}, Ljava/util/List;->iterator()Ljava/util/Iterator;

    move-result-object v3

    :goto_1
    invoke-interface {v3}, Ljava/util/Iterator;->hasNext()Z

    move-result v5

    if-eqz v5, :cond_2

    invoke-interface {v3}, Ljava/util/Iterator;->next()Ljava/lang/Object;

    move-result-object v5

    check-cast v5, Ljava/lang/String;

    invoke-virtual {v1}, Ljava/lang/StringBuilder;->length()I

    move-result v6

    if-lez v6, :cond_1

    const-string v6, ", "

    goto :goto_2

    :cond_1
    const-string v6, ""

    :goto_2
    invoke-virtual {v1, v6}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    invoke-virtual {v1, v5}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    goto :goto_1

    :cond_2
    sget-object v3, Lorg/love2d/android/PortraitText;->OTHER_VERSION:Lorg/love2d/android/PortraitText;

    const/4 v5, 0x2

    new-array v5, v5, [Ljava/lang/Object;

    aput-object v0, v5, v4

    aput-object v1, v5, v2

    invoke-virtual {v3, v5}, Lorg/love2d/android/PortraitText;->get([Ljava/lang/Object;)Ljava/lang/String;

    move-result-object p1

    :cond_3
    invoke-static {p0}, Lorg/love2d/android/PortraitLauncher;->game(Landroid/content/Context;)Ljava/io/File;

    move-result-object v0

    invoke-virtual {v0}, Ljava/io/File;->isFile()Z

    move-result v0

    if-eqz v0, :cond_4

    iget-object v0, p2, Lorg/love2d/android/PortraitLauncher$Source;->id:Ljava/lang/String;

    iget-object v1, p0, Lorg/love2d/android/PortraitLauncher;->settings:Ljava/util/Properties;

    const-string v2, "source"

    invoke-virtual {v1, v2}, Ljava/util/Properties;->getProperty(Ljava/lang/String;)Ljava/lang/String;

    move-result-object v1

    invoke-virtual {v0, v1}, Ljava/lang/String;->equals(Ljava/lang/Object;)Z

    move-result v0

    if-eqz v0, :cond_4

    iget-object v0, p0, Lorg/love2d/android/PortraitLauncher;->settings:Ljava/util/Properties;

    const-string v1, "refused"

    new-instance v2, Ljava/lang/StringBuilder;

    invoke-direct {v2}, Ljava/lang/StringBuilder;-><init>()V

    iget-object v3, p0, Lorg/love2d/android/PortraitLauncher;->installer:Lorg/love2d/android/PortraitInstaller;

    invoke-virtual {v3}, Lorg/love2d/android/PortraitInstaller;->version()Ljava/lang/String;

    move-result-object v3

    invoke-virtual {v2, v3}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    const-string v3, " "

    invoke-virtual {v2, v3}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    iget-object p2, p2, Lorg/love2d/android/PortraitLauncher$Source;->stamp:Ljava/lang/String;

    invoke-virtual {v2, p2}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    invoke-virtual {v2}, Ljava/lang/StringBuilder;->toString()Ljava/lang/String;

    move-result-object p2

    invoke-virtual {v0, v1, p2}, Ljava/util/Properties;->setProperty(Ljava/lang/String;Ljava/lang/String;)Ljava/lang/Object;

    invoke-direct {p0}, Lorg/love2d/android/PortraitLauncher;->store()V
    :try_end_0
    .catch Ljava/io/IOException; {:try_start_0 .. :try_end_0} :catch_0

    goto :goto_3

    :catch_0
    move-exception p2

    const-string v0, "launcher"

    invoke-static {v0, p2}, Lorg/love2d/android/PortraitExternalStorage;->warn(Ljava/lang/String;Ljava/lang/Throwable;)V

    :cond_4
    :goto_3
    invoke-direct {p0, p1}, Lorg/love2d/android/PortraitLauncher;->show(Ljava/lang/String;)V

    return-void
.end method

.method private find()Ljava/util/List;
    .locals 11
    .annotation system Ldalvik/annotation/Signature;
        value = {
            "()",
            "Ljava/util/List<",
            "Lorg/love2d/android/PortraitLauncher$Source;",
            ">;"
        }
    .end annotation

    new-instance v0, Ljava/util/ArrayList;

    invoke-direct {v0}, Ljava/util/ArrayList;-><init>()V

    sget-object v1, Lorg/love2d/android/PortraitLauncher;->PACKAGES:[Ljava/lang/String;

    array-length v2, v1

    const/4 v3, 0x0

    const/4 v4, 0x0

    :goto_0
    if-ge v4, v2, :cond_1

    aget-object v5, v1, v4

    invoke-static {p0, v5}, Lorg/love2d/android/PortraitLauncher;->fromPackage(Landroid/content/Context;Ljava/lang/String;)Lorg/love2d/android/PortraitLauncher$Source;

    move-result-object v5

    if-eqz v5, :cond_0

    invoke-interface {v0, v5}, Ljava/util/List;->add(Ljava/lang/Object;)Z

    :cond_0
    add-int/lit8 v4, v4, 0x1

    goto :goto_0

    :cond_1
    invoke-direct {p0}, Lorg/love2d/android/PortraitLauncher;->picked()Ljava/io/File;

    move-result-object v1

    if-eqz v1, :cond_2

    invoke-static {v1}, Lorg/love2d/android/PortraitLauncher;->fromFile(Ljava/io/File;)Lorg/love2d/android/PortraitLauncher$Source;

    move-result-object v1

    invoke-interface {v0, v1}, Ljava/util/List;->add(Ljava/lang/Object;)Z

    :cond_2
    invoke-static {}, Landroid/os/Environment;->getExternalStorageDirectory()Ljava/io/File;

    move-result-object v1

    const-string v2, "Documents"

    const-string v4, "Documents/Balatro"

    const-string v5, "Download"

    filled-new-array {v5, v2, v4}, [Ljava/lang/String;

    move-result-object v2

    const/4 v4, 0x0

    :goto_1
    const/4 v5, 0x3

    if-ge v4, v5, :cond_7

    aget-object v5, v2, v4

    new-instance v6, Ljava/io/File;

    invoke-direct {v6, v1, v5}, Ljava/io/File;-><init>(Ljava/io/File;Ljava/lang/String;)V

    invoke-virtual {v6}, Ljava/io/File;->listFiles()[Ljava/io/File;

    move-result-object v5

    if-nez v5, :cond_3

    goto :goto_3

    :cond_3
    array-length v6, v5

    const/4 v7, 0x0

    :goto_2
    if-ge v7, v6, :cond_6

    aget-object v8, v5, v7

    invoke-virtual {v8}, Ljava/io/File;->getName()Ljava/lang/String;

    move-result-object v9

    sget-object v10, Ljava/util/Locale;->ROOT:Ljava/util/Locale;

    invoke-virtual {v9, v10}, Ljava/lang/String;->toLowerCase(Ljava/util/Locale;)Ljava/lang/String;

    move-result-object v9

    const-string v10, "balatro.exe"

    invoke-virtual {v9, v10}, Ljava/lang/String;->equals(Ljava/lang/Object;)Z

    move-result v10

    if-nez v10, :cond_4

    const-string v10, "balatro.love"

    invoke-virtual {v9, v10}, Ljava/lang/String;->equals(Ljava/lang/Object;)Z

    move-result v9

    if-eqz v9, :cond_5

    :cond_4
    invoke-static {v8}, Lorg/love2d/android/PortraitLauncher;->fromFile(Ljava/io/File;)Lorg/love2d/android/PortraitLauncher$Source;

    move-result-object v8

    invoke-interface {v0, v8}, Ljava/util/List;->add(Ljava/lang/Object;)Z

    :cond_5
    add-int/lit8 v7, v7, 0x1

    goto :goto_2

    :cond_6
    :goto_3
    add-int/lit8 v4, v4, 0x1

    goto :goto_1

    :cond_7
    new-instance v1, Ljava/util/ArrayList;

    invoke-direct {v1}, Ljava/util/ArrayList;-><init>()V

    invoke-interface {v0}, Ljava/util/List;->iterator()Ljava/util/Iterator;

    move-result-object v0

    :cond_8
    :goto_4
    invoke-interface {v0}, Ljava/util/Iterator;->hasNext()Z

    move-result v2

    if-eqz v2, :cond_9

    invoke-interface {v0}, Ljava/util/Iterator;->next()Ljava/lang/Object;

    move-result-object v2

    check-cast v2, Lorg/love2d/android/PortraitLauncher$Source;

    invoke-direct {p0, v2}, Lorg/love2d/android/PortraitLauncher;->check(Lorg/love2d/android/PortraitLauncher$Source;)Z

    move-result v3

    if-eqz v3, :cond_8

    invoke-interface {v1, v2}, Ljava/util/List;->add(Ljava/lang/Object;)Z

    goto :goto_4

    :cond_9
    return-object v1
.end method

.method private static fromFile(Ljava/io/File;)Lorg/love2d/android/PortraitLauncher$Source;
    .locals 5

    new-instance v0, Lorg/love2d/android/PortraitLauncher$Source;

    new-instance v1, Ljava/lang/StringBuilder;

    const-string v2, "file:"

    invoke-direct {v1, v2}, Ljava/lang/StringBuilder;-><init>(Ljava/lang/String;)V

    invoke-virtual {p0}, Ljava/io/File;->getPath()Ljava/lang/String;

    move-result-object v2

    invoke-virtual {v1, v2}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    invoke-virtual {v1}, Ljava/lang/StringBuilder;->toString()Ljava/lang/String;

    move-result-object v1

    new-instance v2, Ljava/lang/StringBuilder;

    invoke-direct {v2}, Ljava/lang/StringBuilder;-><init>()V

    invoke-virtual {p0}, Ljava/io/File;->length()J

    move-result-wide v3

    invoke-virtual {v2, v3, v4}, Ljava/lang/StringBuilder;->append(J)Ljava/lang/StringBuilder;

    const-string v3, "-"

    invoke-virtual {v2, v3}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    invoke-virtual {p0}, Ljava/io/File;->lastModified()J

    move-result-wide v3

    invoke-virtual {v2, v3, v4}, Ljava/lang/StringBuilder;->append(J)Ljava/lang/StringBuilder;

    invoke-virtual {v2}, Ljava/lang/StringBuilder;->toString()Ljava/lang/String;

    move-result-object v2

    invoke-direct {v0, v1, p0, v2}, Lorg/love2d/android/PortraitLauncher$Source;-><init>(Ljava/lang/String;Ljava/io/File;Ljava/lang/String;)V

    return-object v0
.end method

.method private static fromPackage(Landroid/content/Context;Ljava/lang/String;)Lorg/love2d/android/PortraitLauncher$Source;
    .locals 4

    const-string v0, "package:"

    :try_start_0
    invoke-virtual {p0}, Landroid/content/Context;->getPackageManager()Landroid/content/pm/PackageManager;

    move-result-object p0

    const/4 v1, 0x0

    invoke-virtual {p0, p1, v1}, Landroid/content/pm/PackageManager;->getPackageInfo(Ljava/lang/String;I)Landroid/content/pm/PackageInfo;

    move-result-object p0

    new-instance v1, Lorg/love2d/android/PortraitLauncher$Source;

    new-instance v2, Ljava/lang/StringBuilder;

    invoke-direct {v2, v0}, Ljava/lang/StringBuilder;-><init>(Ljava/lang/String;)V

    invoke-virtual {v2, p1}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    invoke-virtual {v2}, Ljava/lang/StringBuilder;->toString()Ljava/lang/String;

    move-result-object p1

    new-instance v0, Ljava/io/File;

    iget-object v2, p0, Landroid/content/pm/PackageInfo;->applicationInfo:Landroid/content/pm/ApplicationInfo;

    iget-object v2, v2, Landroid/content/pm/ApplicationInfo;->sourceDir:Ljava/lang/String;

    invoke-direct {v0, v2}, Ljava/io/File;-><init>(Ljava/lang/String;)V

    iget-wide v2, p0, Landroid/content/pm/PackageInfo;->lastUpdateTime:J

    invoke-static {v2, v3}, Ljava/lang/String;->valueOf(J)Ljava/lang/String;

    move-result-object p0

    invoke-direct {v1, p1, v0, p0}, Lorg/love2d/android/PortraitLauncher$Source;-><init>(Ljava/lang/String;Ljava/io/File;Ljava/lang/String;)V
    :try_end_0
    .catch Landroid/content/pm/PackageManager$NameNotFoundException; {:try_start_0 .. :try_end_0} :catch_0

    return-object v1

    :catch_0
    const/4 p0, 0x0

    return-object p0
.end method

.method private static game(Landroid/content/Context;)Ljava/io/File;
    .locals 2

    new-instance v0, Ljava/io/File;

    invoke-static {p0}, Lorg/love2d/android/PortraitLauncher;->home(Landroid/content/Context;)Ljava/io/File;

    move-result-object p0

    const-string v1, "game.love"

    invoke-direct {v0, p0, v1}, Ljava/io/File;-><init>(Ljava/io/File;Ljava/lang/String;)V

    return-object v0
.end method

.method private static home(Landroid/content/Context;)Ljava/io/File;
    .locals 2

    new-instance v0, Ljava/io/File;

    invoke-static {p0}, Lorg/love2d/android/PortraitExternalStorage;->saveRoot(Landroid/content/Context;)Ljava/io/File;

    move-result-object p0

    const-string v1, "portrait_launcher"

    invoke-direct {v0, p0, v1}, Ljava/io/File;-><init>(Ljava/io/File;Ljava/lang/String;)V

    return-object v0
.end method

.method private importSave()V
    .locals 3
    .annotation system Ldalvik/annotation/Throws;
        value = {
            Ljava/io/IOException;
        }
    .end annotation

    iget-boolean v0, p0, Lorg/love2d/android/PortraitLauncher;->saveChosen:Z

    if-nez v0, :cond_0

    return-void

    :cond_0
    invoke-static {}, Lorg/love2d/android/PortraitExternalStorage;->hasAccess()Z

    move-result v0

    if-eqz v0, :cond_1

    invoke-static {}, Lorg/love2d/android/PortraitExternalStorage;->freshBackup()Ljava/io/File;

    move-result-object v0

    goto :goto_0

    :cond_1
    new-instance v0, Ljava/io/File;

    invoke-static {p0}, Lorg/love2d/android/PortraitExternalStorage;->saveRoot(Landroid/content/Context;)Ljava/io/File;

    move-result-object v1

    const-string v2, "backups"

    invoke-direct {v0, v1, v2}, Ljava/io/File;-><init>(Ljava/io/File;Ljava/lang/String;)V

    invoke-static {v0}, Lorg/love2d/android/PortraitExternalStorage;->backupIn(Ljava/io/File;)Ljava/io/File;

    move-result-object v0

    :goto_0
    invoke-direct {p0}, Lorg/love2d/android/PortraitLauncher;->saveFile()Ljava/io/File;

    move-result-object v1

    invoke-static {p0}, Lorg/love2d/android/PortraitExternalStorage;->savesFolder(Landroid/content/Context;)Ljava/io/File;

    move-result-object v2

    invoke-static {v1, v2, v0}, Lorg/love2d/android/PortraitInstaller;->importSaves(Ljava/io/File;Ljava/io/File;Ljava/io/File;)V

    invoke-direct {p0}, Lorg/love2d/android/PortraitLauncher;->saveFile()Ljava/io/File;

    move-result-object v0

    invoke-virtual {v0}, Ljava/io/File;->delete()Z

    const/4 v0, 0x0

    iput-boolean v0, p0, Lorg/love2d/android/PortraitLauncher;->saveChosen:Z

    return-void
.end method

.method private inner()Ljava/io/File;
    .locals 3

    new-instance v0, Ljava/io/File;

    invoke-static {p0}, Lorg/love2d/android/PortraitLauncher;->home(Landroid/content/Context;)Ljava/io/File;

    move-result-object v1

    const-string v2, "inner.love"

    invoke-direct {v0, v1, v2}, Ljava/io/File;-><init>(Ljava/io/File;Ljava/lang/String;)V

    return-object v0
.end method

.method private install(Z)V
    .locals 6

    iget-object v3, p0, Lorg/love2d/android/PortraitLauncher;->chosen:Lorg/love2d/android/PortraitLauncher$Source;

    iget-object v0, p0, Lorg/love2d/android/PortraitLauncher;->steamodded:Landroid/widget/Switch;

    invoke-virtual {v0}, Landroid/widget/Switch;->isChecked()Z

    move-result v5

    invoke-direct {p0}, Lorg/love2d/android/PortraitLauncher;->options()Ljava/util/Set;

    move-result-object v4

    new-instance v0, Lorg/love2d/android/PortraitLauncher$12;

    move-object v1, p0

    move v2, p1

    invoke-direct/range {v0 .. v5}, Lorg/love2d/android/PortraitLauncher$12;-><init>(Lorg/love2d/android/PortraitLauncher;ZLorg/love2d/android/PortraitLauncher$Source;Ljava/util/Set;Z)V

    invoke-virtual {v0}, Lorg/love2d/android/PortraitLauncher$12;->start()V

    return-void
.end method

.method private static installer(Landroid/content/Context;)Lorg/love2d/android/PortraitInstaller;
    .locals 2

    new-instance v0, Lorg/love2d/android/PortraitInstaller;

    new-instance v1, Lorg/love2d/android/PortraitLauncher$1;

    invoke-direct {v1, p0}, Lorg/love2d/android/PortraitLauncher$1;-><init>(Landroid/content/Context;)V

    invoke-direct {v0, v1}, Lorg/love2d/android/PortraitInstaller;-><init>(Lorg/love2d/android/PortraitInstaller$Payload;)V

    return-object v0
.end method

.method private label(Ljava/lang/String;II)Landroid/widget/TextView;
    .locals 1

    new-instance v0, Landroid/widget/TextView;

    invoke-direct {v0, p0}, Landroid/widget/TextView;-><init>(Landroid/content/Context;)V

    invoke-virtual {v0, p1}, Landroid/widget/TextView;->setText(Ljava/lang/CharSequence;)V

    int-to-float p1, p2

    invoke-virtual {v0, p1}, Landroid/widget/TextView;->setTextSize(F)V

    invoke-virtual {v0, p3}, Landroid/widget/TextView;->setTextColor(I)V

    return-object v0
.end method

.method private static load(Landroid/content/Context;)Ljava/util/Properties;
    .locals 4

    new-instance v0, Ljava/util/Properties;

    invoke-direct {v0}, Ljava/util/Properties;-><init>()V

    :try_start_0
    new-instance v1, Ljava/io/FileInputStream;

    new-instance v2, Ljava/io/File;

    invoke-static {p0}, Lorg/love2d/android/PortraitLauncher;->home(Landroid/content/Context;)Ljava/io/File;

    move-result-object p0

    const-string v3, "installed.properties"

    invoke-direct {v2, p0, v3}, Ljava/io/File;-><init>(Ljava/io/File;Ljava/lang/String;)V

    invoke-direct {v1, v2}, Ljava/io/FileInputStream;-><init>(Ljava/io/File;)V
    :try_end_0
    .catch Ljava/io/IOException; {:try_start_0 .. :try_end_0} :catch_0

    :try_start_1
    invoke-virtual {v0, v1}, Ljava/util/Properties;->load(Ljava/io/InputStream;)V
    :try_end_1
    .catchall {:try_start_1 .. :try_end_1} :catchall_0

    :try_start_2
    invoke-virtual {v1}, Ljava/io/InputStream;->close()V

    return-object v0

    :catchall_0
    move-exception p0

    invoke-virtual {v1}, Ljava/io/InputStream;->close()V

    throw p0
    :try_end_2
    .catch Ljava/io/IOException; {:try_start_2 .. :try_end_2} :catch_0

    :catch_0
    return-object v0
.end method

.method private look(Z)V
    .locals 1

    new-instance v0, Lorg/love2d/android/PortraitLauncher$11;

    invoke-direct {v0, p0, p1}, Lorg/love2d/android/PortraitLauncher$11;-><init>(Lorg/love2d/android/PortraitLauncher;Z)V

    invoke-virtual {v0}, Lorg/love2d/android/PortraitLauncher$11;->start()V

    return-void
.end method

.method private modsPath()Ljava/lang/String;
    .locals 1

    invoke-static {}, Lorg/love2d/android/PortraitExternalStorage;->hasAccess()Z

    move-result v0

    if-eqz v0, :cond_0

    const-string v0, "Documents/Balatro/ASET/Mods"

    return-object v0

    :cond_0
    const-string v0, "ASET/Mods"

    return-object v0
.end method

.method private offer()V
    .locals 5

    const-string v0, "launcher"

    sget v1, Landroid/os/Build$VERSION;->SDK_INT:I

    const/16 v2, 0x19

    if-ge v1, v2, :cond_0

    goto :goto_0

    :cond_0
    new-instance v1, Landroid/content/Intent;

    const-string v2, "android.intent.action.MAIN"

    invoke-direct {v1, v2}, Landroid/content/Intent;-><init>(Ljava/lang/String;)V

    const-string v2, "org.love2d.android.PortraitStorageGate"

    invoke-virtual {v1, p0, v2}, Landroid/content/Intent;->setClassName(Landroid/content/Context;Ljava/lang/String;)Landroid/content/Intent;

    move-result-object v1

    const-string v2, "portrait_launcher"

    const/4 v3, 0x1

    invoke-virtual {v1, v2, v3}, Landroid/content/Intent;->putExtra(Ljava/lang/String;Z)Landroid/content/Intent;

    move-result-object v1

    :try_start_0
    const-class v2, Landroid/content/pm/ShortcutManager;

    invoke-virtual {p0, v2}, Lorg/love2d/android/PortraitLauncher;->getSystemService(Ljava/lang/Class;)Ljava/lang/Object;

    move-result-object v2

    check-cast v2, Landroid/content/pm/ShortcutManager;

    new-instance v3, Landroid/content/pm/ShortcutInfo$Builder;

    invoke-direct {v3, p0, v0}, Landroid/content/pm/ShortcutInfo$Builder;-><init>(Landroid/content/Context;Ljava/lang/String;)V

    const-string v4, "Launcher"

    invoke-virtual {v3, v4}, Landroid/content/pm/ShortcutInfo$Builder;->setShortLabel(Ljava/lang/CharSequence;)Landroid/content/pm/ShortcutInfo$Builder;

    move-result-object v3

    invoke-virtual {v3, v1}, Landroid/content/pm/ShortcutInfo$Builder;->setIntent(Landroid/content/Intent;)Landroid/content/pm/ShortcutInfo$Builder;

    move-result-object v1

    invoke-virtual {p0}, Lorg/love2d/android/PortraitLauncher;->getApplicationInfo()Landroid/content/pm/ApplicationInfo;

    move-result-object v3

    iget v3, v3, Landroid/content/pm/ApplicationInfo;->icon:I

    invoke-static {p0, v3}, Landroid/graphics/drawable/Icon;->createWithResource(Landroid/content/Context;I)Landroid/graphics/drawable/Icon;

    move-result-object v3

    invoke-virtual {v1, v3}, Landroid/content/pm/ShortcutInfo$Builder;->setIcon(Landroid/graphics/drawable/Icon;)Landroid/content/pm/ShortcutInfo$Builder;

    move-result-object v1

    invoke-virtual {v1}, Landroid/content/pm/ShortcutInfo$Builder;->build()Landroid/content/pm/ShortcutInfo;

    move-result-object v1

    invoke-static {v1}, Ljava/util/Collections;->singletonList(Ljava/lang/Object;)Ljava/util/List;

    move-result-object v1

    invoke-virtual {v2, v1}, Landroid/content/pm/ShortcutManager;->setDynamicShortcuts(Ljava/util/List;)Z
    :try_end_0
    .catch Ljava/lang/RuntimeException; {:try_start_0 .. :try_end_0} :catch_0

    return-void

    :catch_0
    move-exception v1

    invoke-static {v0, v1}, Lorg/love2d/android/PortraitExternalStorage;->warn(Ljava/lang/String;Ljava/lang/Throwable;)V

    :goto_0
    return-void
.end method

.method private open()V
    .locals 2

    invoke-direct {p0}, Lorg/love2d/android/PortraitLauncher;->stopGame()V

    new-instance v0, Landroid/content/Intent;

    invoke-direct {v0}, Landroid/content/Intent;-><init>()V

    const-string v1, "org.love2d.android.GameActivity"

    invoke-virtual {v0, p0, v1}, Landroid/content/Intent;->setClassName(Landroid/content/Context;Ljava/lang/String;)Landroid/content/Intent;

    move-result-object v0

    invoke-virtual {p0, v0}, Lorg/love2d/android/PortraitLauncher;->startActivity(Landroid/content/Intent;)V

    invoke-virtual {p0}, Lorg/love2d/android/PortraitLauncher;->finish()V

    return-void
.end method

.method private openDiscord()V
    .locals 4

    const/4 v0, 0x1

    :try_start_0
    new-instance v1, Landroid/content/Intent;

    const-string v2, "android.intent.action.VIEW"

    const-string v3, "https://discord.com/developers/applications"

    invoke-static {v3}, Landroid/net/Uri;->parse(Ljava/lang/String;)Landroid/net/Uri;

    move-result-object v3

    invoke-direct {v1, v2, v3}, Landroid/content/Intent;-><init>(Ljava/lang/String;Landroid/net/Uri;)V

    invoke-virtual {p0, v1}, Lorg/love2d/android/PortraitLauncher;->startActivity(Landroid/content/Intent;)V

    iput-boolean v0, p0, Lorg/love2d/android/PortraitLauncher;->discordAwaited:Z
    :try_end_0
    .catch Ljava/lang/RuntimeException; {:try_start_0 .. :try_end_0} :catch_0

    return-void

    :catch_0
    move-exception v1

    sget-object v2, Lorg/love2d/android/PortraitText;->FAILED:Lorg/love2d/android/PortraitText;

    invoke-virtual {v1}, Ljava/lang/RuntimeException;->getMessage()Ljava/lang/String;

    move-result-object v1

    new-array v0, v0, [Ljava/lang/Object;

    const/4 v3, 0x0

    aput-object v1, v0, v3

    invoke-virtual {v2, v0}, Lorg/love2d/android/PortraitText;->get([Ljava/lang/Object;)Ljava/lang/String;

    move-result-object v0

    invoke-direct {p0, v0}, Lorg/love2d/android/PortraitLauncher;->show(Ljava/lang/String;)V

    invoke-direct {p0}, Lorg/love2d/android/PortraitLauncher;->refresh()V

    return-void
.end method

.method private option(Landroid/widget/LinearLayout;Ljava/lang/String;Ljava/lang/String;Ljava/lang/String;Z)Landroid/widget/Switch;
    .locals 1

    new-instance v0, Landroid/widget/Switch;

    invoke-direct {v0, p0}, Landroid/widget/Switch;-><init>(Landroid/content/Context;)V

    invoke-virtual {v0, p2}, Landroid/widget/Switch;->setText(Ljava/lang/CharSequence;)V

    const/high16 p2, 0x41800000    # 16.0f

    invoke-virtual {v0, p2}, Landroid/widget/Switch;->setTextSize(F)V

    sget p2, Lorg/love2d/android/PortraitLauncher;->TEXT:I

    invoke-virtual {v0, p2}, Landroid/widget/Switch;->setTextColor(I)V

    const/high16 p2, 0x42400000    # 48.0f

    invoke-direct {p0, p2}, Lorg/love2d/android/PortraitLauncher;->dp(F)I

    move-result p2

    invoke-virtual {v0, p2}, Landroid/widget/Switch;->setMinHeight(I)V

    iget-object p2, p0, Lorg/love2d/android/PortraitLauncher;->settings:Ljava/util/Properties;

    invoke-static {p5}, Ljava/lang/String;->valueOf(Z)Ljava/lang/String;

    move-result-object p5

    invoke-virtual {p2, p4, p5}, Ljava/util/Properties;->getProperty(Ljava/lang/String;Ljava/lang/String;)Ljava/lang/String;

    move-result-object p2

    invoke-static {p2}, Ljava/lang/Boolean;->parseBoolean(Ljava/lang/String;)Z

    move-result p2

    invoke-virtual {v0, p2}, Landroid/widget/Switch;->setChecked(Z)V

    const/4 p2, 0x2

    invoke-direct {p0, p2}, Lorg/love2d/android/PortraitLauncher;->spaced(I)Landroid/widget/LinearLayout$LayoutParams;

    move-result-object p2

    invoke-virtual {p1, v0, p2}, Landroid/widget/LinearLayout;->addView(Landroid/view/View;Landroid/view/ViewGroup$LayoutParams;)V

    const/16 p2, 0xe

    sget p4, Lorg/love2d/android/PortraitLauncher;->MUTED:I

    invoke-direct {p0, p3, p2, p4}, Lorg/love2d/android/PortraitLauncher;->label(Ljava/lang/String;II)Landroid/widget/TextView;

    move-result-object p2

    invoke-virtual {p1, p2}, Landroid/widget/LinearLayout;->addView(Landroid/view/View;)V

    return-object v0
.end method

.method private options()Ljava/util/Set;
    .locals 2
    .annotation system Ldalvik/annotation/Signature;
        value = {
            "()",
            "Ljava/util/Set<",
            "Ljava/lang/String;",
            ">;"
        }
    .end annotation

    new-instance v0, Ljava/util/HashSet;

    invoke-direct {v0}, Ljava/util/HashSet;-><init>()V

    iget-object v1, p0, Lorg/love2d/android/PortraitLauncher;->readabletro:Landroid/widget/Switch;

    invoke-virtual {v1}, Landroid/widget/Switch;->isChecked()Z

    move-result v1

    if-eqz v1, :cond_0

    const-string v1, "readabletro"

    invoke-interface {v0, v1}, Ljava/util/Set;->add(Ljava/lang/Object;)Z

    :cond_0
    iget-object v1, p0, Lorg/love2d/android/PortraitLauncher;->crt:Landroid/widget/Switch;

    invoke-virtual {v1}, Landroid/widget/Switch;->isChecked()Z

    move-result v1

    if-nez v1, :cond_1

    const-string v1, "nocrt"

    invoke-interface {v0, v1}, Ljava/util/Set;->add(Ljava/lang/Object;)Z

    :cond_1
    return-object v0
.end method

.method private pick(I)V
    .locals 3

    :try_start_0
    new-instance v0, Landroid/content/Intent;

    const-string v1, "android.intent.action.OPEN_DOCUMENT"

    invoke-direct {v0, v1}, Landroid/content/Intent;-><init>(Ljava/lang/String;)V

    const-string v1, "android.intent.category.OPENABLE"

    invoke-virtual {v0, v1}, Landroid/content/Intent;->addCategory(Ljava/lang/String;)Landroid/content/Intent;

    move-result-object v0

    const/4 v1, 0x2

    if-ne p1, v1, :cond_0

    const-string v1, "application/zip"

    goto :goto_0

    :cond_0
    const-string v1, "*/*"

    :goto_0
    invoke-virtual {v0, v1}, Landroid/content/Intent;->setType(Ljava/lang/String;)Landroid/content/Intent;

    move-result-object v0

    invoke-virtual {p0, v0, p1}, Lorg/love2d/android/PortraitLauncher;->startActivityForResult(Landroid/content/Intent;I)V
    :try_end_0
    .catch Ljava/lang/RuntimeException; {:try_start_0 .. :try_end_0} :catch_0

    return-void

    :catch_0
    move-exception p1

    sget-object v0, Lorg/love2d/android/PortraitText;->FAILED:Lorg/love2d/android/PortraitText;

    invoke-virtual {p1}, Ljava/lang/RuntimeException;->getMessage()Ljava/lang/String;

    move-result-object p1

    const/4 v1, 0x1

    new-array v1, v1, [Ljava/lang/Object;

    const/4 v2, 0x0

    aput-object p1, v1, v2

    invoke-virtual {v0, v1}, Lorg/love2d/android/PortraitText;->get([Ljava/lang/Object;)Ljava/lang/String;

    move-result-object p1

    invoke-direct {p0, p1}, Lorg/love2d/android/PortraitLauncher;->show(Ljava/lang/String;)V

    invoke-direct {p0}, Lorg/love2d/android/PortraitLauncher;->refresh()V

    return-void
.end method

.method private picked()Ljava/io/File;
    .locals 6

    invoke-direct {p0}, Lorg/love2d/android/PortraitLauncher;->pickedFolder()Ljava/io/File;

    move-result-object v0

    invoke-virtual {v0}, Ljava/io/File;->listFiles()[Ljava/io/File;

    move-result-object v0

    if-eqz v0, :cond_1

    array-length v1, v0

    const/4 v2, 0x0

    :goto_0
    if-ge v2, v1, :cond_1

    aget-object v3, v0, v2

    invoke-virtual {v3}, Ljava/io/File;->getName()Ljava/lang/String;

    move-result-object v4

    const-string v5, ".part"

    invoke-virtual {v4, v5}, Ljava/lang/String;->endsWith(Ljava/lang/String;)Z

    move-result v4

    if-nez v4, :cond_0

    return-object v3

    :cond_0
    add-int/lit8 v2, v2, 0x1

    goto :goto_0

    :cond_1
    const/4 v0, 0x0

    return-object v0
.end method

.method private pickedFolder()Ljava/io/File;
    .locals 3

    new-instance v0, Ljava/io/File;

    invoke-static {p0}, Lorg/love2d/android/PortraitLauncher;->home(Landroid/content/Context;)Ljava/io/File;

    move-result-object v1

    const-string v2, "picked"

    invoke-direct {v0, v1, v2}, Ljava/io/File;-><init>(Ljava/io/File;Ljava/lang/String;)V

    return-object v0
.end method

.method private play()V
    .locals 1

    iget-boolean v0, p0, Lorg/love2d/android/PortraitLauncher;->saveChosen:Z

    if-nez v0, :cond_0

    invoke-direct {p0}, Lorg/love2d/android/PortraitLauncher;->open()V

    return-void

    :cond_0
    new-instance v0, Lorg/love2d/android/PortraitLauncher$13;

    invoke-direct {v0, p0}, Lorg/love2d/android/PortraitLauncher$13;-><init>(Lorg/love2d/android/PortraitLauncher;)V

    invoke-virtual {v0}, Lorg/love2d/android/PortraitLauncher$13;->start()V

    return-void
.end method

.method private refresh()V
    .locals 12

    invoke-static {p0}, Lorg/love2d/android/PortraitLauncher;->game(Landroid/content/Context;)Ljava/io/File;

    move-result-object v0

    invoke-virtual {v0}, Ljava/io/File;->isFile()Z

    move-result v0

    iget-boolean v1, p0, Lorg/love2d/android/PortraitLauncher;->busy:Z

    xor-int/lit8 v2, v1, 0x1

    const/4 v3, 0x3

    new-array v4, v3, [Landroid/view/View;

    iget-object v5, p0, Lorg/love2d/android/PortraitLauncher;->readabletro:Landroid/widget/Switch;

    const/4 v6, 0x0

    aput-object v5, v4, v6

    iget-object v5, p0, Lorg/love2d/android/PortraitLauncher;->crt:Landroid/widget/Switch;

    const/4 v7, 0x1

    aput-object v5, v4, v7

    iget-object v5, p0, Lorg/love2d/android/PortraitLauncher;->steamodded:Landroid/widget/Switch;

    const/4 v8, 0x2

    aput-object v5, v4, v8

    const/4 v5, 0x0

    :goto_0
    if-ge v5, v3, :cond_0

    aget-object v9, v4, v5

    invoke-virtual {v9, v2}, Landroid/view/View;->setEnabled(Z)V

    add-int/lit8 v5, v5, 0x1

    goto :goto_0

    :cond_0
    const/4 v4, 0x6

    new-array v5, v4, [Landroid/view/View;

    iget-object v9, p0, Lorg/love2d/android/PortraitLauncher;->chooseGame:Landroid/widget/TextView;

    aput-object v9, v5, v6

    iget-object v9, p0, Lorg/love2d/android/PortraitLauncher;->chooseSave:Landroid/widget/TextView;

    aput-object v9, v5, v7

    iget-object v9, p0, Lorg/love2d/android/PortraitLauncher;->openDiscord:Landroid/widget/TextView;

    aput-object v9, v5, v8

    iget-object v8, p0, Lorg/love2d/android/PortraitLauncher;->enableDiscord:Landroid/widget/TextView;

    aput-object v8, v5, v3

    const/4 v3, 0x4

    iget-object v8, p0, Lorg/love2d/android/PortraitLauncher;->chooseDiscord:Landroid/widget/TextView;

    aput-object v8, v5, v3

    const/4 v3, 0x5

    iget-object v8, p0, Lorg/love2d/android/PortraitLauncher;->removeDiscord:Landroid/widget/TextView;

    aput-object v8, v5, v3

    const/4 v3, 0x0

    :goto_1
    if-ge v3, v4, :cond_2

    aget-object v8, v5, v3

    invoke-virtual {v8, v2}, Landroid/view/View;->setEnabled(Z)V

    if-nez v1, :cond_1

    const/high16 v9, 0x3f800000    # 1.0f

    goto :goto_2

    :cond_1
    const v9, 0x3ecccccd    # 0.4f

    :goto_2
    invoke-virtual {v8, v9}, Landroid/view/View;->setAlpha(F)V

    add-int/lit8 v3, v3, 0x1

    goto :goto_1

    :cond_2
    invoke-virtual {p0}, Lorg/love2d/android/PortraitLauncher;->getFilesDir()Ljava/io/File;

    move-result-object v2

    invoke-static {v2}, Lorg/love2d/android/PortraitDiscord;->isInstalled(Ljava/io/File;)Z

    move-result v2

    iget-boolean v3, p0, Lorg/love2d/android/PortraitLauncher;->discordInside:Z

    if-nez v3, :cond_3

    sget v3, Landroid/os/Build$VERSION;->SDK_INT:I

    const/16 v4, 0x1d

    if-lt v3, v4, :cond_3

    const/4 v3, 0x1

    goto :goto_3

    :cond_3
    const/4 v3, 0x0

    :goto_3
    if-eqz v3, :cond_4

    if-nez v2, :cond_4

    const/4 v4, 0x1

    goto :goto_4

    :cond_4
    const/4 v4, 0x0

    :goto_4
    iget-object v5, p0, Lorg/love2d/android/PortraitLauncher;->discordText:Landroid/widget/TextView;

    iget-boolean v8, p0, Lorg/love2d/android/PortraitLauncher;->discordInside:Z

    if-nez v8, :cond_8

    if-eqz v2, :cond_5

    goto :goto_6

    :cond_5
    if-nez v3, :cond_6

    sget-object v7, Lorg/love2d/android/PortraitText;->DISCORD_OLD:Lorg/love2d/android/PortraitText;

    new-array v8, v6, [Ljava/lang/Object;

    invoke-virtual {v7, v8}, Lorg/love2d/android/PortraitText;->get([Ljava/lang/Object;)Ljava/lang/String;

    move-result-object v7

    goto :goto_7

    :cond_6
    new-instance v8, Ljava/lang/StringBuilder;

    invoke-direct {v8}, Ljava/lang/StringBuilder;-><init>()V

    sget-object v9, Lorg/love2d/android/PortraitText;->DISCORD_INFO:Lorg/love2d/android/PortraitText;

    new-array v10, v6, [Ljava/lang/Object;

    invoke-virtual {v9, v10}, Lorg/love2d/android/PortraitText;->get([Ljava/lang/Object;)Ljava/lang/String;

    move-result-object v9

    invoke-virtual {v8, v9}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    iget-object v9, p0, Lorg/love2d/android/PortraitLauncher;->discordFound:Ljava/io/File;

    if-nez v9, :cond_7

    const-string v7, ""

    goto :goto_5

    :cond_7
    new-instance v9, Ljava/lang/StringBuilder;

    const-string v10, "\n"

    invoke-direct {v9, v10}, Ljava/lang/StringBuilder;-><init>(Ljava/lang/String;)V

    sget-object v10, Lorg/love2d/android/PortraitText;->DISCORD_FOUND:Lorg/love2d/android/PortraitText;

    iget-object v11, p0, Lorg/love2d/android/PortraitLauncher;->discordFound:Ljava/io/File;

    invoke-virtual {v11}, Ljava/io/File;->getName()Ljava/lang/String;

    move-result-object v11

    new-array v7, v7, [Ljava/lang/Object;

    aput-object v11, v7, v6

    invoke-virtual {v10, v7}, Lorg/love2d/android/PortraitText;->get([Ljava/lang/Object;)Ljava/lang/String;

    move-result-object v7

    invoke-virtual {v9, v7}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    invoke-virtual {v9}, Ljava/lang/StringBuilder;->toString()Ljava/lang/String;

    move-result-object v7

    :goto_5
    invoke-virtual {v8, v7}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    invoke-virtual {v8}, Ljava/lang/StringBuilder;->toString()Ljava/lang/String;

    move-result-object v7

    goto :goto_7

    :cond_8
    :goto_6
    sget-object v7, Lorg/love2d/android/PortraitText;->DISCORD_READY:Lorg/love2d/android/PortraitText;

    new-array v8, v6, [Ljava/lang/Object;

    invoke-virtual {v7, v8}, Lorg/love2d/android/PortraitText;->get([Ljava/lang/Object;)Ljava/lang/String;

    move-result-object v7

    :goto_7
    invoke-virtual {v5, v7}, Landroid/widget/TextView;->setText(Ljava/lang/CharSequence;)V

    iget-object v5, p0, Lorg/love2d/android/PortraitLauncher;->discordSteps:Landroid/widget/TextView;

    const/16 v7, 0x8

    if-eqz v4, :cond_9

    iget-object v8, p0, Lorg/love2d/android/PortraitLauncher;->discordFound:Ljava/io/File;

    if-nez v8, :cond_9

    const/4 v8, 0x0

    goto :goto_8

    :cond_9
    const/16 v8, 0x8

    :goto_8
    invoke-virtual {v5, v8}, Landroid/widget/TextView;->setVisibility(I)V

    iget-object v5, p0, Lorg/love2d/android/PortraitLauncher;->openDiscord:Landroid/widget/TextView;

    if-eqz v4, :cond_a

    const/4 v8, 0x0

    goto :goto_9

    :cond_a
    const/16 v8, 0x8

    :goto_9
    invoke-virtual {v5, v8}, Landroid/widget/TextView;->setVisibility(I)V

    iget-object v5, p0, Lorg/love2d/android/PortraitLauncher;->enableDiscord:Landroid/widget/TextView;

    if-eqz v4, :cond_b

    iget-object v8, p0, Lorg/love2d/android/PortraitLauncher;->discordFound:Ljava/io/File;

    if-eqz v8, :cond_b

    const/4 v8, 0x0

    goto :goto_a

    :cond_b
    const/16 v8, 0x8

    :goto_a
    invoke-virtual {v5, v8}, Landroid/widget/TextView;->setVisibility(I)V

    iget-object v5, p0, Lorg/love2d/android/PortraitLauncher;->chooseDiscord:Landroid/widget/TextView;

    if-eqz v4, :cond_c

    const/4 v4, 0x0

    goto :goto_b

    :cond_c
    const/16 v4, 0x8

    :goto_b
    invoke-virtual {v5, v4}, Landroid/widget/TextView;->setVisibility(I)V

    iget-object v4, p0, Lorg/love2d/android/PortraitLauncher;->removeDiscord:Landroid/widget/TextView;

    if-eqz v3, :cond_d

    if-eqz v2, :cond_d

    const/4 v2, 0x0

    goto :goto_c

    :cond_d
    const/16 v2, 0x8

    :goto_c
    invoke-virtual {v4, v2}, Landroid/widget/TextView;->setVisibility(I)V

    iget-object v2, p0, Lorg/love2d/android/PortraitLauncher;->message:Landroid/widget/TextView;

    invoke-virtual {v2}, Landroid/widget/TextView;->getText()Ljava/lang/CharSequence;

    move-result-object v3

    invoke-interface {v3}, Ljava/lang/CharSequence;->length()I

    move-result v3

    if-lez v3, :cond_e

    const/4 v3, 0x0

    goto :goto_d

    :cond_e
    const/16 v3, 0x8

    :goto_d
    invoke-virtual {v2, v3}, Landroid/widget/TextView;->setVisibility(I)V

    iget-object v2, p0, Lorg/love2d/android/PortraitLauncher;->progress:Landroid/widget/ProgressBar;

    iget-boolean v3, p0, Lorg/love2d/android/PortraitLauncher;->busy:Z

    if-eqz v3, :cond_f

    const/4 v3, 0x0

    goto :goto_e

    :cond_f
    const/16 v3, 0x8

    :goto_e
    invoke-virtual {v2, v3}, Landroid/widget/ProgressBar;->setVisibility(I)V

    iget-object v2, p0, Lorg/love2d/android/PortraitLauncher;->install:Landroid/widget/TextView;

    if-nez v1, :cond_10

    iget-object v3, p0, Lorg/love2d/android/PortraitLauncher;->chosen:Lorg/love2d/android/PortraitLauncher$Source;

    if-eqz v3, :cond_10

    const/4 v3, 0x0

    goto :goto_f

    :cond_10
    const/16 v3, 0x8

    :goto_f
    invoke-virtual {v2, v3}, Landroid/widget/TextView;->setVisibility(I)V

    iget-object v2, p0, Lorg/love2d/android/PortraitLauncher;->play:Landroid/widget/TextView;

    if-nez v1, :cond_11

    if-eqz v0, :cond_11

    goto :goto_10

    :cond_11
    const/16 v6, 0x8

    :goto_10
    invoke-virtual {v2, v6}, Landroid/widget/TextView;->setVisibility(I)V

    iget-boolean v0, p0, Lorg/love2d/android/PortraitLauncher;->busy:Z

    const/16 v1, 0x80

    if-eqz v0, :cond_12

    invoke-virtual {p0}, Lorg/love2d/android/PortraitLauncher;->getWindow()Landroid/view/Window;

    move-result-object v0

    invoke-virtual {v0, v1}, Landroid/view/Window;->addFlags(I)V

    return-void

    :cond_12
    invoke-virtual {p0}, Lorg/love2d/android/PortraitLauncher;->getWindow()Landroid/view/Window;

    move-result-object v0

    invoke-virtual {v0, v1}, Landroid/view/Window;->clearFlags(I)V

    return-void
.end method

.method private removeDiscord()V
    .locals 4

    :try_start_0
    invoke-virtual {p0}, Lorg/love2d/android/PortraitLauncher;->getFilesDir()Ljava/io/File;

    move-result-object v0

    invoke-static {v0}, Lorg/love2d/android/PortraitDiscord;->remove(Ljava/io/File;)V

    const-string v0, ""

    invoke-direct {p0, v0}, Lorg/love2d/android/PortraitLauncher;->show(Ljava/lang/String;)V
    :try_end_0
    .catch Ljava/io/IOException; {:try_start_0 .. :try_end_0} :catch_0

    goto :goto_0

    :catch_0
    move-exception v0

    sget-object v1, Lorg/love2d/android/PortraitText;->FAILED:Lorg/love2d/android/PortraitText;

    invoke-virtual {v0}, Ljava/io/IOException;->getMessage()Ljava/lang/String;

    move-result-object v0

    const/4 v2, 0x1

    new-array v2, v2, [Ljava/lang/Object;

    const/4 v3, 0x0

    aput-object v0, v2, v3

    invoke-virtual {v1, v2}, Lorg/love2d/android/PortraitText;->get([Ljava/lang/Object;)Ljava/lang/String;

    move-result-object v0

    invoke-direct {p0, v0}, Lorg/love2d/android/PortraitLauncher;->show(Ljava/lang/String;)V

    :goto_0
    invoke-direct {p0}, Lorg/love2d/android/PortraitLauncher;->refresh()V

    return-void
.end method

.method private saveFile()Ljava/io/File;
    .locals 3

    new-instance v0, Ljava/io/File;

    invoke-static {p0}, Lorg/love2d/android/PortraitLauncher;->home(Landroid/content/Context;)Ljava/io/File;

    move-result-object v1

    const-string v2, "save.zip"

    invoke-direct {v0, v1, v2}, Ljava/io/File;-><init>(Ljava/io/File;Ljava/lang/String;)V

    return-object v0
.end method

.method private screen()Landroid/view/View;
    .locals 15

    const-string v7, "launcher"

    invoke-virtual {p0}, Lorg/love2d/android/PortraitLauncher;->getWindow()Landroid/view/Window;

    move-result-object v0

    sget v2, Lorg/love2d/android/PortraitLauncher;->BACKGROUND:I

    invoke-virtual {v0, v2}, Landroid/view/Window;->setStatusBarColor(I)V

    invoke-virtual {p0}, Lorg/love2d/android/PortraitLauncher;->getWindow()Landroid/view/Window;

    move-result-object v0

    invoke-virtual {v0, v2}, Landroid/view/Window;->setNavigationBarColor(I)V

    invoke-direct {p0}, Lorg/love2d/android/PortraitLauncher;->column()Landroid/widget/LinearLayout;

    move-result-object v8

    const/high16 v0, 0x41a00000    # 20.0f

    invoke-direct {p0, v0}, Lorg/love2d/android/PortraitLauncher;->dp(F)I

    move-result v2

    const/high16 v3, 0x41e00000    # 28.0f

    invoke-direct {p0, v3}, Lorg/love2d/android/PortraitLauncher;->dp(F)I

    move-result v3

    invoke-direct {p0, v0}, Lorg/love2d/android/PortraitLauncher;->dp(F)I

    move-result v0

    const/high16 v4, 0x41c00000    # 24.0f

    invoke-direct {p0, v4}, Lorg/love2d/android/PortraitLauncher;->dp(F)I

    move-result v4

    invoke-virtual {v8, v2, v3, v0, v4}, Landroid/widget/LinearLayout;->setPadding(IIII)V

    const/16 v0, 0x1c

    sget v2, Lorg/love2d/android/PortraitLauncher;->TEXT:I

    const-string v3, "Balatro Portrait"

    invoke-direct {p0, v3, v0, v2}, Lorg/love2d/android/PortraitLauncher;->label(Ljava/lang/String;II)Landroid/widget/TextView;

    move-result-object v0

    sget-object v2, Landroid/graphics/Typeface;->DEFAULT_BOLD:Landroid/graphics/Typeface;

    invoke-virtual {v0, v2}, Landroid/widget/TextView;->setTypeface(Landroid/graphics/Typeface;)V

    invoke-virtual {v8, v0}, Landroid/widget/LinearLayout;->addView(Landroid/view/View;)V

    const-string v9, ""

    const/4 v10, 0x1

    :try_start_0
    iget-object v0, p0, Lorg/love2d/android/PortraitLauncher;->installer:Lorg/love2d/android/PortraitInstaller;

    const-string v2, "version.txt"

    invoke-virtual {v0, v2}, Lorg/love2d/android/PortraitInstaller;->lines(Ljava/lang/String;)Ljava/util/List;

    move-result-object v0

    invoke-interface {v0, v10}, Ljava/util/List;->get(I)Ljava/lang/Object;

    move-result-object v0

    check-cast v0, Ljava/lang/String;
    :try_end_0
    .catch Ljava/io/IOException; {:try_start_0 .. :try_end_0} :catch_0

    goto :goto_0

    :catch_0
    move-exception v0

    invoke-static {v7, v0}, Lorg/love2d/android/PortraitExternalStorage;->warn(Ljava/lang/String;Ljava/lang/Throwable;)V

    move-object v0, v9

    :goto_0
    sget v2, Lorg/love2d/android/PortraitLauncher;->MUTED:I

    const/16 v11, 0xe

    invoke-direct {p0, v0, v11, v2}, Lorg/love2d/android/PortraitLauncher;->label(Ljava/lang/String;II)Landroid/widget/TextView;

    move-result-object v0

    invoke-virtual {v8, v0}, Landroid/widget/LinearLayout;->addView(Landroid/view/View;)V

    sget-object v0, Lorg/love2d/android/PortraitText;->GAME:Lorg/love2d/android/PortraitText;

    invoke-direct {p0, v8, v0}, Lorg/love2d/android/PortraitLauncher;->card(Landroid/widget/LinearLayout;Lorg/love2d/android/PortraitText;)Landroid/widget/LinearLayout;

    move-result-object v0

    sget-object v2, Lorg/love2d/android/PortraitText;->LOOKING:Lorg/love2d/android/PortraitText;

    const/4 v12, 0x0

    new-array v3, v12, [Ljava/lang/Object;

    invoke-virtual {v2, v3}, Lorg/love2d/android/PortraitText;->get([Ljava/lang/Object;)Ljava/lang/String;

    move-result-object v2

    sget v3, Lorg/love2d/android/PortraitLauncher;->TEXT:I

    const/16 v13, 0x10

    invoke-direct {p0, v2, v13, v3}, Lorg/love2d/android/PortraitLauncher;->label(Ljava/lang/String;II)Landroid/widget/TextView;

    move-result-object v2

    iput-object v2, p0, Lorg/love2d/android/PortraitLauncher;->gameText:Landroid/widget/TextView;

    invoke-virtual {v0, v2}, Landroid/widget/LinearLayout;->addView(Landroid/view/View;)V

    invoke-direct {p0}, Lorg/love2d/android/PortraitLauncher;->column()Landroid/widget/LinearLayout;

    move-result-object v2

    iput-object v2, p0, Lorg/love2d/android/PortraitLauncher;->games:Landroid/widget/LinearLayout;

    invoke-virtual {v0, v2}, Landroid/widget/LinearLayout;->addView(Landroid/view/View;)V

    sget-object v2, Lorg/love2d/android/PortraitText;->CHOOSE_GAME:Lorg/love2d/android/PortraitText;

    sget v3, Lorg/love2d/android/PortraitLauncher;->CARD:I

    new-instance v4, Lorg/love2d/android/PortraitLauncher$2;

    invoke-direct {v4, p0}, Lorg/love2d/android/PortraitLauncher$2;-><init>(Lorg/love2d/android/PortraitLauncher;)V

    invoke-direct {p0, v2, v3, v4}, Lorg/love2d/android/PortraitLauncher;->button(Lorg/love2d/android/PortraitText;ILandroid/view/View$OnClickListener;)Landroid/widget/TextView;

    move-result-object v2

    iput-object v2, p0, Lorg/love2d/android/PortraitLauncher;->chooseGame:Landroid/widget/TextView;

    const/16 v14, 0xc

    invoke-direct {p0, v14}, Lorg/love2d/android/PortraitLauncher;->spaced(I)Landroid/widget/LinearLayout$LayoutParams;

    move-result-object v3

    invoke-virtual {v0, v2, v3}, Landroid/widget/LinearLayout;->addView(Landroid/view/View;Landroid/view/ViewGroup$LayoutParams;)V

    sget-object v0, Lorg/love2d/android/PortraitText;->OPTIONS:Lorg/love2d/android/PortraitText;

    invoke-direct {p0, v8, v0}, Lorg/love2d/android/PortraitLauncher;->card(Landroid/widget/LinearLayout;Lorg/love2d/android/PortraitText;)Landroid/widget/LinearLayout;

    move-result-object v2

    sget-object v0, Lorg/love2d/android/PortraitText;->READABLETRO:Lorg/love2d/android/PortraitText;

    new-array v3, v12, [Ljava/lang/Object;

    invoke-virtual {v0, v3}, Lorg/love2d/android/PortraitText;->get([Ljava/lang/Object;)Ljava/lang/String;

    move-result-object v3

    sget-object v0, Lorg/love2d/android/PortraitText;->READABLETRO_INFO:Lorg/love2d/android/PortraitText;

    new-array v4, v12, [Ljava/lang/Object;

    invoke-virtual {v0, v4}, Lorg/love2d/android/PortraitText;->get([Ljava/lang/Object;)Ljava/lang/String;

    move-result-object v4

    const-string v5, "readabletro"

    const/4 v6, 0x1

    move-object v1, p0

    invoke-direct/range {v1 .. v6}, Lorg/love2d/android/PortraitLauncher;->option(Landroid/widget/LinearLayout;Ljava/lang/String;Ljava/lang/String;Ljava/lang/String;Z)Landroid/widget/Switch;

    move-result-object v0

    iput-object v0, p0, Lorg/love2d/android/PortraitLauncher;->readabletro:Landroid/widget/Switch;

    sget-object v0, Lorg/love2d/android/PortraitText;->CRT:Lorg/love2d/android/PortraitText;

    new-array v3, v12, [Ljava/lang/Object;

    invoke-virtual {v0, v3}, Lorg/love2d/android/PortraitText;->get([Ljava/lang/Object;)Ljava/lang/String;

    move-result-object v3

    sget-object v0, Lorg/love2d/android/PortraitText;->CRT_INFO:Lorg/love2d/android/PortraitText;

    new-array v4, v12, [Ljava/lang/Object;

    invoke-virtual {v0, v4}, Lorg/love2d/android/PortraitText;->get([Ljava/lang/Object;)Ljava/lang/String;

    move-result-object v4

    const-string v5, "crt"

    invoke-direct/range {v1 .. v6}, Lorg/love2d/android/PortraitLauncher;->option(Landroid/widget/LinearLayout;Ljava/lang/String;Ljava/lang/String;Ljava/lang/String;Z)Landroid/widget/Switch;

    move-result-object v0

    iput-object v0, p0, Lorg/love2d/android/PortraitLauncher;->crt:Landroid/widget/Switch;

    :try_start_1
    iget-object v0, p0, Lorg/love2d/android/PortraitLauncher;->installer:Lorg/love2d/android/PortraitInstaller;

    invoke-virtual {v0}, Lorg/love2d/android/PortraitInstaller;->steamodded()Ljava/lang/String;

    move-result-object v0
    :try_end_1
    .catch Ljava/io/IOException; {:try_start_1 .. :try_end_1} :catch_1

    goto :goto_1

    :catch_1
    move-exception v0

    invoke-static {v7, v0}, Lorg/love2d/android/PortraitExternalStorage;->warn(Ljava/lang/String;Ljava/lang/Throwable;)V

    move-object v0, v9

    :goto_1
    sget-object v3, Lorg/love2d/android/PortraitText;->STEAMODDED:Lorg/love2d/android/PortraitText;

    new-array v4, v10, [Ljava/lang/Object;

    aput-object v0, v4, v12

    invoke-virtual {v3, v4}, Lorg/love2d/android/PortraitText;->get([Ljava/lang/Object;)Ljava/lang/String;

    move-result-object v0

    invoke-virtual {v0}, Ljava/lang/String;->trim()Ljava/lang/String;

    move-result-object v3

    sget-object v0, Lorg/love2d/android/PortraitText;->STEAMODDED_INFO:Lorg/love2d/android/PortraitText;

    invoke-direct {p0}, Lorg/love2d/android/PortraitLauncher;->modsPath()Ljava/lang/String;

    move-result-object v4

    new-array v5, v10, [Ljava/lang/Object;

    aput-object v4, v5, v12

    invoke-virtual {v0, v5}, Lorg/love2d/android/PortraitText;->get([Ljava/lang/Object;)Ljava/lang/String;

    move-result-object v4

    const-string v5, "steamodded"

    const/4 v6, 0x0

    move-object v1, p0

    invoke-direct/range {v1 .. v6}, Lorg/love2d/android/PortraitLauncher;->option(Landroid/widget/LinearLayout;Ljava/lang/String;Ljava/lang/String;Ljava/lang/String;Z)Landroid/widget/Switch;

    move-result-object v0

    iput-object v0, p0, Lorg/love2d/android/PortraitLauncher;->steamodded:Landroid/widget/Switch;

    sget-object v0, Lorg/love2d/android/PortraitText;->DISCORD:Lorg/love2d/android/PortraitText;

    invoke-direct {p0, v8, v0}, Lorg/love2d/android/PortraitLauncher;->card(Landroid/widget/LinearLayout;Lorg/love2d/android/PortraitText;)Landroid/widget/LinearLayout;

    move-result-object v0

    sget v2, Lorg/love2d/android/PortraitLauncher;->TEXT:I

    invoke-direct {p0, v9, v13, v2}, Lorg/love2d/android/PortraitLauncher;->label(Ljava/lang/String;II)Landroid/widget/TextView;

    move-result-object v3

    iput-object v3, p0, Lorg/love2d/android/PortraitLauncher;->discordText:Landroid/widget/TextView;

    invoke-virtual {v0, v3}, Landroid/widget/LinearLayout;->addView(Landroid/view/View;)V

    sget-object v3, Lorg/love2d/android/PortraitText;->DISCORD_STEPS:Lorg/love2d/android/PortraitText;

    invoke-static {}, Lorg/love2d/android/PortraitExternalStorage;->hasAccess()Z

    move-result v4

    if-eqz v4, :cond_0

    sget-object v4, Lorg/love2d/android/PortraitText;->DISCORD_COMES:Lorg/love2d/android/PortraitText;

    goto :goto_2

    :cond_0
    sget-object v4, Lorg/love2d/android/PortraitText;->DISCORD_PICK:Lorg/love2d/android/PortraitText;

    :goto_2
    new-array v5, v12, [Ljava/lang/Object;

    invoke-virtual {v4, v5}, Lorg/love2d/android/PortraitText;->get([Ljava/lang/Object;)Ljava/lang/String;

    move-result-object v4

    new-array v5, v10, [Ljava/lang/Object;

    aput-object v4, v5, v12

    invoke-virtual {v3, v5}, Lorg/love2d/android/PortraitText;->get([Ljava/lang/Object;)Ljava/lang/String;

    move-result-object v3

    sget v4, Lorg/love2d/android/PortraitLauncher;->MUTED:I

    invoke-direct {p0, v3, v11, v4}, Lorg/love2d/android/PortraitLauncher;->label(Ljava/lang/String;II)Landroid/widget/TextView;

    move-result-object v3

    iput-object v3, p0, Lorg/love2d/android/PortraitLauncher;->discordSteps:Landroid/widget/TextView;

    const/16 v4, 0x8

    invoke-direct {p0, v4}, Lorg/love2d/android/PortraitLauncher;->spaced(I)Landroid/widget/LinearLayout$LayoutParams;

    move-result-object v5

    invoke-virtual {v0, v3, v5}, Landroid/widget/LinearLayout;->addView(Landroid/view/View;Landroid/view/ViewGroup$LayoutParams;)V

    sget-object v3, Lorg/love2d/android/PortraitText;->OPEN_DISCORD:Lorg/love2d/android/PortraitText;

    sget v5, Lorg/love2d/android/PortraitLauncher;->CARD:I

    new-instance v6, Lorg/love2d/android/PortraitLauncher$3;

    invoke-direct {v6, p0}, Lorg/love2d/android/PortraitLauncher$3;-><init>(Lorg/love2d/android/PortraitLauncher;)V

    invoke-direct {p0, v3, v5, v6}, Lorg/love2d/android/PortraitLauncher;->button(Lorg/love2d/android/PortraitText;ILandroid/view/View$OnClickListener;)Landroid/widget/TextView;

    move-result-object v3

    iput-object v3, p0, Lorg/love2d/android/PortraitLauncher;->openDiscord:Landroid/widget/TextView;

    invoke-direct {p0, v14}, Lorg/love2d/android/PortraitLauncher;->spaced(I)Landroid/widget/LinearLayout$LayoutParams;

    move-result-object v6

    invoke-virtual {v0, v3, v6}, Landroid/widget/LinearLayout;->addView(Landroid/view/View;Landroid/view/ViewGroup$LayoutParams;)V

    sget-object v3, Lorg/love2d/android/PortraitText;->ENABLE_DISCORD:Lorg/love2d/android/PortraitText;

    sget v6, Lorg/love2d/android/PortraitLauncher;->BLUE:I

    new-instance v7, Lorg/love2d/android/PortraitLauncher$4;

    invoke-direct {v7, p0}, Lorg/love2d/android/PortraitLauncher$4;-><init>(Lorg/love2d/android/PortraitLauncher;)V

    invoke-direct {p0, v3, v6, v7}, Lorg/love2d/android/PortraitLauncher;->button(Lorg/love2d/android/PortraitText;ILandroid/view/View$OnClickListener;)Landroid/widget/TextView;

    move-result-object v3

    iput-object v3, p0, Lorg/love2d/android/PortraitLauncher;->enableDiscord:Landroid/widget/TextView;

    invoke-direct {p0, v14}, Lorg/love2d/android/PortraitLauncher;->spaced(I)Landroid/widget/LinearLayout$LayoutParams;

    move-result-object v7

    invoke-virtual {v0, v3, v7}, Landroid/widget/LinearLayout;->addView(Landroid/view/View;Landroid/view/ViewGroup$LayoutParams;)V

    sget-object v3, Lorg/love2d/android/PortraitText;->CHOOSE_DISCORD:Lorg/love2d/android/PortraitText;

    new-instance v7, Lorg/love2d/android/PortraitLauncher$5;

    invoke-direct {v7, p0}, Lorg/love2d/android/PortraitLauncher$5;-><init>(Lorg/love2d/android/PortraitLauncher;)V

    invoke-direct {p0, v3, v5, v7}, Lorg/love2d/android/PortraitLauncher;->button(Lorg/love2d/android/PortraitText;ILandroid/view/View$OnClickListener;)Landroid/widget/TextView;

    move-result-object v3

    iput-object v3, p0, Lorg/love2d/android/PortraitLauncher;->chooseDiscord:Landroid/widget/TextView;

    invoke-direct {p0, v4}, Lorg/love2d/android/PortraitLauncher;->spaced(I)Landroid/widget/LinearLayout$LayoutParams;

    move-result-object v7

    invoke-virtual {v0, v3, v7}, Landroid/widget/LinearLayout;->addView(Landroid/view/View;Landroid/view/ViewGroup$LayoutParams;)V

    sget-object v3, Lorg/love2d/android/PortraitText;->REMOVE_DISCORD:Lorg/love2d/android/PortraitText;

    new-instance v7, Lorg/love2d/android/PortraitLauncher$6;

    invoke-direct {v7, p0}, Lorg/love2d/android/PortraitLauncher$6;-><init>(Lorg/love2d/android/PortraitLauncher;)V

    invoke-direct {p0, v3, v5, v7}, Lorg/love2d/android/PortraitLauncher;->button(Lorg/love2d/android/PortraitText;ILandroid/view/View$OnClickListener;)Landroid/widget/TextView;

    move-result-object v3

    iput-object v3, p0, Lorg/love2d/android/PortraitLauncher;->removeDiscord:Landroid/widget/TextView;

    invoke-direct {p0, v4}, Lorg/love2d/android/PortraitLauncher;->spaced(I)Landroid/widget/LinearLayout$LayoutParams;

    move-result-object v7

    invoke-virtual {v0, v3, v7}, Landroid/widget/LinearLayout;->addView(Landroid/view/View;Landroid/view/ViewGroup$LayoutParams;)V

    sget-object v0, Lorg/love2d/android/PortraitText;->SAVE:Lorg/love2d/android/PortraitText;

    invoke-direct {p0, v8, v0}, Lorg/love2d/android/PortraitLauncher;->card(Landroid/widget/LinearLayout;Lorg/love2d/android/PortraitText;)Landroid/widget/LinearLayout;

    move-result-object v0

    sget-object v3, Lorg/love2d/android/PortraitText;->SAVE_INFO:Lorg/love2d/android/PortraitText;

    new-array v7, v12, [Ljava/lang/Object;

    invoke-virtual {v3, v7}, Lorg/love2d/android/PortraitText;->get([Ljava/lang/Object;)Ljava/lang/String;

    move-result-object v3

    invoke-direct {p0, v3, v13, v2}, Lorg/love2d/android/PortraitLauncher;->label(Ljava/lang/String;II)Landroid/widget/TextView;

    move-result-object v3

    iput-object v3, p0, Lorg/love2d/android/PortraitLauncher;->saveText:Landroid/widget/TextView;

    invoke-virtual {v0, v3}, Landroid/widget/LinearLayout;->addView(Landroid/view/View;)V

    sget-object v3, Lorg/love2d/android/PortraitText;->CHOOSE_SAVE:Lorg/love2d/android/PortraitText;

    new-instance v7, Lorg/love2d/android/PortraitLauncher$7;

    invoke-direct {v7, p0}, Lorg/love2d/android/PortraitLauncher$7;-><init>(Lorg/love2d/android/PortraitLauncher;)V

    invoke-direct {p0, v3, v5, v7}, Lorg/love2d/android/PortraitLauncher;->button(Lorg/love2d/android/PortraitText;ILandroid/view/View$OnClickListener;)Landroid/widget/TextView;

    move-result-object v3

    iput-object v3, p0, Lorg/love2d/android/PortraitLauncher;->chooseSave:Landroid/widget/TextView;

    invoke-direct {p0, v14}, Lorg/love2d/android/PortraitLauncher;->spaced(I)Landroid/widget/LinearLayout$LayoutParams;

    move-result-object v5

    invoke-virtual {v0, v3, v5}, Landroid/widget/LinearLayout;->addView(Landroid/view/View;Landroid/view/ViewGroup$LayoutParams;)V

    invoke-direct {p0, v9, v13, v2}, Lorg/love2d/android/PortraitLauncher;->label(Ljava/lang/String;II)Landroid/widget/TextView;

    move-result-object v0

    iput-object v0, p0, Lorg/love2d/android/PortraitLauncher;->message:Landroid/widget/TextView;

    invoke-virtual {v0, v10}, Landroid/widget/TextView;->setAccessibilityLiveRegion(I)V

    iget-object v0, p0, Lorg/love2d/android/PortraitLauncher;->message:Landroid/widget/TextView;

    const/16 v2, 0x14

    invoke-direct {p0, v2}, Lorg/love2d/android/PortraitLauncher;->spaced(I)Landroid/widget/LinearLayout$LayoutParams;

    move-result-object v2

    invoke-virtual {v8, v0, v2}, Landroid/widget/LinearLayout;->addView(Landroid/view/View;Landroid/view/ViewGroup$LayoutParams;)V

    new-instance v0, Landroid/widget/ProgressBar;

    const/4 v2, 0x0

    const v3, 0x1010078

    invoke-direct {v0, p0, v2, v3}, Landroid/widget/ProgressBar;-><init>(Landroid/content/Context;Landroid/util/AttributeSet;I)V

    iput-object v0, p0, Lorg/love2d/android/PortraitLauncher;->progress:Landroid/widget/ProgressBar;

    invoke-static {v6}, Landroid/content/res/ColorStateList;->valueOf(I)Landroid/content/res/ColorStateList;

    move-result-object v2

    invoke-virtual {v0, v2}, Landroid/widget/ProgressBar;->setProgressTintList(Landroid/content/res/ColorStateList;)V

    iget-object v0, p0, Lorg/love2d/android/PortraitLauncher;->progress:Landroid/widget/ProgressBar;

    invoke-direct {p0, v4}, Lorg/love2d/android/PortraitLauncher;->spaced(I)Landroid/widget/LinearLayout$LayoutParams;

    move-result-object v2

    invoke-virtual {v8, v0, v2}, Landroid/widget/LinearLayout;->addView(Landroid/view/View;Landroid/view/ViewGroup$LayoutParams;)V

    sget-object v0, Lorg/love2d/android/PortraitText;->INSTALL:Lorg/love2d/android/PortraitText;

    sget v2, Lorg/love2d/android/PortraitLauncher;->RED:I

    new-instance v3, Lorg/love2d/android/PortraitLauncher$8;

    invoke-direct {v3, p0}, Lorg/love2d/android/PortraitLauncher$8;-><init>(Lorg/love2d/android/PortraitLauncher;)V

    invoke-direct {p0, v0, v2, v3}, Lorg/love2d/android/PortraitLauncher;->button(Lorg/love2d/android/PortraitText;ILandroid/view/View$OnClickListener;)Landroid/widget/TextView;

    move-result-object v0

    iput-object v0, p0, Lorg/love2d/android/PortraitLauncher;->install:Landroid/widget/TextView;

    invoke-direct {p0, v14}, Lorg/love2d/android/PortraitLauncher;->spaced(I)Landroid/widget/LinearLayout$LayoutParams;

    move-result-object v2

    invoke-virtual {v8, v0, v2}, Landroid/widget/LinearLayout;->addView(Landroid/view/View;Landroid/view/ViewGroup$LayoutParams;)V

    sget-object v0, Lorg/love2d/android/PortraitText;->PLAY:Lorg/love2d/android/PortraitText;

    new-instance v2, Lorg/love2d/android/PortraitLauncher$9;

    invoke-direct {v2, p0}, Lorg/love2d/android/PortraitLauncher$9;-><init>(Lorg/love2d/android/PortraitLauncher;)V

    invoke-direct {p0, v0, v6, v2}, Lorg/love2d/android/PortraitLauncher;->button(Lorg/love2d/android/PortraitText;ILandroid/view/View$OnClickListener;)Landroid/widget/TextView;

    move-result-object v0

    iput-object v0, p0, Lorg/love2d/android/PortraitLauncher;->play:Landroid/widget/TextView;

    invoke-direct {p0, v14}, Lorg/love2d/android/PortraitLauncher;->spaced(I)Landroid/widget/LinearLayout$LayoutParams;

    move-result-object v2

    invoke-virtual {v8, v0, v2}, Landroid/widget/LinearLayout;->addView(Landroid/view/View;Landroid/view/ViewGroup$LayoutParams;)V

    new-instance v0, Landroid/widget/ScrollView;

    invoke-direct {v0, p0}, Landroid/widget/ScrollView;-><init>(Landroid/content/Context;)V

    sget v2, Lorg/love2d/android/PortraitLauncher;->BACKGROUND:I

    invoke-virtual {v0, v2}, Landroid/widget/ScrollView;->setBackgroundColor(I)V

    invoke-virtual {v0, v10}, Landroid/widget/ScrollView;->setFillViewport(Z)V

    invoke-virtual {v0, v10}, Landroid/widget/ScrollView;->setFitsSystemWindows(Z)V

    invoke-virtual {v0, v8}, Landroid/widget/ScrollView;->addView(Landroid/view/View;)V

    return-object v0
.end method

.method private show(Ljava/lang/String;)V
    .locals 1

    iget-object v0, p0, Lorg/love2d/android/PortraitLauncher;->message:Landroid/widget/TextView;

    invoke-virtual {v0, p1}, Landroid/widget/TextView;->setText(Ljava/lang/CharSequence;)V

    return-void
.end method

.method private showSources()V
    .locals 5

    iget-object v0, p0, Lorg/love2d/android/PortraitLauncher;->gameText:Landroid/widget/TextView;

    iget-object v1, p0, Lorg/love2d/android/PortraitLauncher;->sources:Ljava/util/List;

    invoke-interface {v1}, Ljava/util/List;->isEmpty()Z

    move-result v1

    const/4 v2, 0x0

    if-eqz v1, :cond_0

    const/4 v1, 0x0

    goto :goto_0

    :cond_0
    const/16 v1, 0x8

    :goto_0
    invoke-virtual {v0, v1}, Landroid/widget/TextView;->setVisibility(I)V

    iget-object v0, p0, Lorg/love2d/android/PortraitLauncher;->gameText:Landroid/widget/TextView;

    sget-object v1, Lorg/love2d/android/PortraitText;->NO_GAME:Lorg/love2d/android/PortraitText;

    new-array v3, v2, [Ljava/lang/Object;

    invoke-virtual {v1, v3}, Lorg/love2d/android/PortraitText;->get([Ljava/lang/Object;)Ljava/lang/String;

    move-result-object v1

    invoke-virtual {v0, v1}, Landroid/widget/TextView;->setText(Ljava/lang/CharSequence;)V

    iget-object v0, p0, Lorg/love2d/android/PortraitLauncher;->games:Landroid/widget/LinearLayout;

    invoke-virtual {v0}, Landroid/widget/LinearLayout;->removeAllViews()V

    iget-object v0, p0, Lorg/love2d/android/PortraitLauncher;->sources:Ljava/util/List;

    invoke-interface {v0}, Ljava/util/List;->iterator()Ljava/util/Iterator;

    move-result-object v0

    :goto_1
    invoke-interface {v0}, Ljava/util/Iterator;->hasNext()Z

    move-result v1

    if-eqz v1, :cond_2

    invoke-interface {v0}, Ljava/util/Iterator;->next()Ljava/lang/Object;

    move-result-object v1

    check-cast v1, Lorg/love2d/android/PortraitLauncher$Source;

    new-instance v3, Landroid/widget/RadioButton;

    invoke-direct {v3, p0}, Landroid/widget/RadioButton;-><init>(Landroid/content/Context;)V

    invoke-virtual {v1}, Lorg/love2d/android/PortraitLauncher$Source;->label()Ljava/lang/String;

    move-result-object v4

    invoke-virtual {v3, v4}, Landroid/widget/RadioButton;->setText(Ljava/lang/CharSequence;)V

    const/high16 v4, 0x41800000    # 16.0f

    invoke-virtual {v3, v4}, Landroid/widget/RadioButton;->setTextSize(F)V

    sget v4, Lorg/love2d/android/PortraitLauncher;->TEXT:I

    invoke-virtual {v3, v4}, Landroid/widget/RadioButton;->setTextColor(I)V

    invoke-static {v4}, Landroid/content/res/ColorStateList;->valueOf(I)Landroid/content/res/ColorStateList;

    move-result-object v4

    invoke-virtual {v3, v4}, Landroid/widget/RadioButton;->setButtonTintList(Landroid/content/res/ColorStateList;)V

    const/high16 v4, 0x42400000    # 48.0f

    invoke-direct {p0, v4}, Lorg/love2d/android/PortraitLauncher;->dp(F)I

    move-result v4

    invoke-virtual {v3, v4}, Landroid/widget/RadioButton;->setMinHeight(I)V

    iget-object v4, p0, Lorg/love2d/android/PortraitLauncher;->chosen:Lorg/love2d/android/PortraitLauncher$Source;

    if-ne v1, v4, :cond_1

    const/4 v4, 0x1

    goto :goto_2

    :cond_1
    const/4 v4, 0x0

    :goto_2
    invoke-virtual {v3, v4}, Landroid/widget/RadioButton;->setChecked(Z)V

    new-instance v4, Lorg/love2d/android/PortraitLauncher$10;

    invoke-direct {v4, p0, v1}, Lorg/love2d/android/PortraitLauncher$10;-><init>(Lorg/love2d/android/PortraitLauncher;Lorg/love2d/android/PortraitLauncher$Source;)V

    invoke-virtual {v3, v4}, Landroid/widget/RadioButton;->setOnClickListener(Landroid/view/View$OnClickListener;)V

    iget-object v1, p0, Lorg/love2d/android/PortraitLauncher;->games:Landroid/widget/LinearLayout;

    invoke-virtual {v1, v3}, Landroid/widget/LinearLayout;->addView(Landroid/view/View;)V

    goto :goto_1

    :cond_2
    invoke-direct {p0}, Lorg/love2d/android/PortraitLauncher;->refresh()V

    return-void
.end method

.method private spaced(I)Landroid/widget/LinearLayout$LayoutParams;
    .locals 3

    new-instance v0, Landroid/widget/LinearLayout$LayoutParams;

    const/4 v1, -0x1

    const/4 v2, -0x2

    invoke-direct {v0, v1, v2}, Landroid/widget/LinearLayout$LayoutParams;-><init>(II)V

    int-to-float p1, p1

    invoke-direct {p0, p1}, Lorg/love2d/android/PortraitLauncher;->dp(F)I

    move-result p1

    iput p1, v0, Landroid/widget/LinearLayout$LayoutParams;->topMargin:I

    return-object v0
.end method

.method private stopGame()V
    .locals 5

    const-string v0, "activity"

    invoke-virtual {p0, v0}, Lorg/love2d/android/PortraitLauncher;->getSystemService(Ljava/lang/String;)Ljava/lang/Object;

    move-result-object v0

    check-cast v0, Landroid/app/ActivityManager;

    invoke-virtual {v0}, Landroid/app/ActivityManager;->getRunningAppProcesses()Ljava/util/List;

    move-result-object v0

    if-nez v0, :cond_0

    goto :goto_2

    :cond_0
    invoke-interface {v0}, Ljava/util/List;->iterator()Ljava/util/Iterator;

    move-result-object v0

    :cond_1
    :goto_0
    invoke-interface {v0}, Ljava/util/Iterator;->hasNext()Z

    move-result v1

    if-eqz v1, :cond_3

    invoke-interface {v0}, Ljava/util/Iterator;->next()Ljava/lang/Object;

    move-result-object v1

    check-cast v1, Landroid/app/ActivityManager$RunningAppProcessInfo;

    iget-object v2, v1, Landroid/app/ActivityManager$RunningAppProcessInfo;->processName:Ljava/lang/String;

    invoke-virtual {p0}, Lorg/love2d/android/PortraitLauncher;->getPackageName()Ljava/lang/String;

    move-result-object v3

    invoke-virtual {v2, v3}, Ljava/lang/String;->equals(Ljava/lang/Object;)Z

    move-result v2

    if-nez v2, :cond_2

    goto :goto_0

    :cond_2
    iget v2, v1, Landroid/app/ActivityManager$RunningAppProcessInfo;->pid:I

    invoke-static {v2}, Landroid/os/Process;->killProcess(I)V

    new-instance v2, Ljava/io/File;

    new-instance v3, Ljava/lang/StringBuilder;

    const-string v4, "/proc/"

    invoke-direct {v3, v4}, Ljava/lang/StringBuilder;-><init>(Ljava/lang/String;)V

    iget v1, v1, Landroid/app/ActivityManager$RunningAppProcessInfo;->pid:I

    invoke-virtual {v3, v1}, Ljava/lang/StringBuilder;->append(I)Ljava/lang/StringBuilder;

    invoke-virtual {v3}, Ljava/lang/StringBuilder;->toString()Ljava/lang/String;

    move-result-object v1

    invoke-direct {v2, v1}, Ljava/io/File;-><init>(Ljava/lang/String;)V

    const/4 v1, 0x0

    :goto_1
    const/16 v3, 0x32

    if-ge v1, v3, :cond_1

    invoke-virtual {v2}, Ljava/io/File;->exists()Z

    move-result v3

    if-eqz v3, :cond_1

    const-wide/16 v3, 0x14

    invoke-static {v3, v4}, Landroid/os/SystemClock;->sleep(J)V

    add-int/lit8 v1, v1, 0x1

    goto :goto_1

    :cond_3
    :goto_2
    return-void
.end method

.method private store()V
    .locals 4
    .annotation system Ldalvik/annotation/Throws;
        value = {
            Ljava/io/IOException;
        }
    .end annotation

    invoke-static {p0}, Lorg/love2d/android/PortraitLauncher;->home(Landroid/content/Context;)Ljava/io/File;

    move-result-object v0

    invoke-static {v0}, Lorg/love2d/android/PortraitExternalStorage;->mkdirs(Ljava/io/File;)V

    new-instance v0, Ljava/io/FileOutputStream;

    new-instance v1, Ljava/io/File;

    invoke-static {p0}, Lorg/love2d/android/PortraitLauncher;->home(Landroid/content/Context;)Ljava/io/File;

    move-result-object v2

    const-string v3, "installed.properties"

    invoke-direct {v1, v2, v3}, Ljava/io/File;-><init>(Ljava/io/File;Ljava/lang/String;)V

    invoke-direct {v0, v1}, Ljava/io/FileOutputStream;-><init>(Ljava/io/File;)V

    :try_start_0
    iget-object v1, p0, Lorg/love2d/android/PortraitLauncher;->settings:Ljava/util/Properties;

    const/4 v2, 0x0

    invoke-virtual {v1, v0, v2}, Ljava/util/Properties;->store(Ljava/io/OutputStream;Ljava/lang/String;)V
    :try_end_0
    .catchall {:try_start_0 .. :try_end_0} :catchall_0

    invoke-virtual {v0}, Ljava/io/OutputStream;->close()V

    return-void

    :catchall_0
    move-exception v1

    invoke-virtual {v0}, Ljava/io/OutputStream;->close()V

    throw v1
.end method

.method private take(ILandroid/content/Intent;)V
    .locals 1

    invoke-virtual {p2}, Landroid/content/Intent;->getData()Landroid/net/Uri;

    move-result-object p2

    new-instance v0, Lorg/love2d/android/PortraitLauncher$16;

    invoke-direct {v0, p0, p1, p2}, Lorg/love2d/android/PortraitLauncher$16;-><init>(Lorg/love2d/android/PortraitLauncher;ILandroid/net/Uri;)V

    invoke-virtual {v0}, Lorg/love2d/android/PortraitLauncher$16;->start()V

    return-void
.end method

.method static wanted(Landroid/content/Context;Z)Z
    .locals 6

    const/4 v0, 0x0

    :try_start_0
    invoke-static {p0}, Lorg/love2d/android/PortraitLauncher;->installer(Landroid/content/Context;)Lorg/love2d/android/PortraitInstaller;

    move-result-object v1

    invoke-virtual {v1}, Lorg/love2d/android/PortraitInstaller;->version()Ljava/lang/String;

    move-result-object v1
    :try_end_0
    .catch Ljava/io/IOException; {:try_start_0 .. :try_end_0} :catch_0

    const/4 v2, 0x1

    if-nez p1, :cond_3

    invoke-static {p0}, Lorg/love2d/android/PortraitLauncher;->game(Landroid/content/Context;)Ljava/io/File;

    move-result-object p1

    invoke-virtual {p1}, Ljava/io/File;->isFile()Z

    move-result p1

    if-nez p1, :cond_0

    goto :goto_0

    :cond_0
    invoke-static {p0}, Lorg/love2d/android/PortraitLauncher;->load(Landroid/content/Context;)Ljava/util/Properties;

    move-result-object p1

    const-string v3, "source"

    const-string v4, ""

    invoke-virtual {p1, v3, v4}, Ljava/util/Properties;->getProperty(Ljava/lang/String;Ljava/lang/String;)Ljava/lang/String;

    move-result-object v3

    const-string v5, "stamp"

    invoke-virtual {p1, v5, v4}, Ljava/util/Properties;->getProperty(Ljava/lang/String;Ljava/lang/String;)Ljava/lang/String;

    move-result-object v4

    const-string v5, "package:"

    invoke-virtual {v3, v5}, Ljava/lang/String;->startsWith(Ljava/lang/String;)Z

    move-result v5

    if-eqz v5, :cond_1

    const/16 v5, 0x8

    invoke-virtual {v3, v5}, Ljava/lang/String;->substring(I)Ljava/lang/String;

    move-result-object v3

    invoke-static {p0, v3}, Lorg/love2d/android/PortraitLauncher;->fromPackage(Landroid/content/Context;Ljava/lang/String;)Lorg/love2d/android/PortraitLauncher$Source;

    move-result-object p0

    if-eqz p0, :cond_1

    iget-object v4, p0, Lorg/love2d/android/PortraitLauncher$Source;->stamp:Ljava/lang/String;

    :cond_1
    new-instance p0, Ljava/lang/StringBuilder;

    invoke-direct {p0}, Ljava/lang/StringBuilder;-><init>()V

    invoke-virtual {p0, v1}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    const-string v1, " "

    invoke-virtual {p0, v1}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    invoke-virtual {p0, v4}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    invoke-virtual {p0}, Ljava/lang/StringBuilder;->toString()Ljava/lang/String;

    move-result-object p0

    const-string v1, "installed"

    invoke-virtual {p1, v1}, Ljava/util/Properties;->getProperty(Ljava/lang/String;)Ljava/lang/String;

    move-result-object v1

    invoke-virtual {p0, v1}, Ljava/lang/String;->equals(Ljava/lang/Object;)Z

    move-result v1

    if-nez v1, :cond_2

    const-string v1, "refused"

    invoke-virtual {p1, v1}, Ljava/util/Properties;->getProperty(Ljava/lang/String;)Ljava/lang/String;

    move-result-object p1

    invoke-virtual {p0, p1}, Ljava/lang/String;->equals(Ljava/lang/Object;)Z

    move-result p0

    if-nez p0, :cond_2

    return v2

    :cond_2
    return v0

    :cond_3
    :goto_0
    return v2

    :catch_0
    return v0
.end method

# virtual methods
.method protected onActivityResult(IILandroid/content/Intent;)V
    .locals 1

    const/4 v0, -0x1

    if-ne p2, v0, :cond_2

    if-eqz p3, :cond_2

    invoke-virtual {p3}, Landroid/content/Intent;->getData()Landroid/net/Uri;

    move-result-object p2

    if-nez p2, :cond_0

    goto :goto_0

    :cond_0
    iget-boolean p2, p0, Lorg/love2d/android/PortraitLauncher;->busy:Z

    if-eqz p2, :cond_1

    iput-object p3, p0, Lorg/love2d/android/PortraitLauncher;->waiting:Landroid/content/Intent;

    iput p1, p0, Lorg/love2d/android/PortraitLauncher;->waitingFor:I

    return-void

    :cond_1
    invoke-direct {p0, p1, p3}, Lorg/love2d/android/PortraitLauncher;->take(ILandroid/content/Intent;)V

    :cond_2
    :goto_0
    return-void
.end method

.method protected onCreate(Landroid/os/Bundle;)V
    .locals 2

    invoke-super {p0, p1}, Landroid/app/Activity;->onCreate(Landroid/os/Bundle;)V

    invoke-static {p0}, Lorg/love2d/android/PortraitLauncher;->installer(Landroid/content/Context;)Lorg/love2d/android/PortraitInstaller;

    move-result-object p1

    iput-object p1, p0, Lorg/love2d/android/PortraitLauncher;->installer:Lorg/love2d/android/PortraitInstaller;

    invoke-static {p0}, Lorg/love2d/android/PortraitLauncher;->load(Landroid/content/Context;)Ljava/util/Properties;

    move-result-object p1

    iput-object p1, p0, Lorg/love2d/android/PortraitLauncher;->settings:Ljava/util/Properties;

    invoke-direct {p0}, Lorg/love2d/android/PortraitLauncher;->saveFile()Ljava/io/File;

    move-result-object p1

    invoke-virtual {p1}, Ljava/io/File;->delete()Z

    invoke-virtual {p0}, Lorg/love2d/android/PortraitLauncher;->getClassLoader()Ljava/lang/ClassLoader;

    move-result-object p1

    invoke-virtual {p0}, Lorg/love2d/android/PortraitLauncher;->getFilesDir()Ljava/io/File;

    move-result-object v0

    invoke-static {p1, v0}, Lorg/love2d/android/PortraitDiscord;->isInside(Ljava/lang/ClassLoader;Ljava/io/File;)Z

    move-result p1

    iput-boolean p1, p0, Lorg/love2d/android/PortraitLauncher;->discordInside:Z

    invoke-direct {p0}, Lorg/love2d/android/PortraitLauncher;->screen()Landroid/view/View;

    move-result-object p1

    invoke-virtual {p0, p1}, Lorg/love2d/android/PortraitLauncher;->setContentView(Landroid/view/View;)V

    invoke-static {p0}, Lorg/love2d/android/PortraitLauncher;->game(Landroid/content/Context;)Ljava/io/File;

    move-result-object p1

    invoke-virtual {p1}, Ljava/io/File;->isFile()Z

    move-result p1

    const/4 v0, 0x0

    if-eqz p1, :cond_0

    invoke-virtual {p0}, Lorg/love2d/android/PortraitLauncher;->getIntent()Landroid/content/Intent;

    move-result-object p1

    const-string v1, "portrait_launcher"

    invoke-virtual {p1, v1, v0}, Landroid/content/Intent;->getBooleanExtra(Ljava/lang/String;Z)Z

    move-result p1

    if-nez p1, :cond_0

    const/4 v0, 0x1

    :cond_0
    invoke-direct {p0, v0}, Lorg/love2d/android/PortraitLauncher;->look(Z)V

    invoke-direct {p0}, Lorg/love2d/android/PortraitLauncher;->offer()V

    return-void
.end method

.method protected onPause()V
    .locals 2

    invoke-super {p0}, Landroid/app/Activity;->onPause()V

    iget-object v0, p0, Lorg/love2d/android/PortraitLauncher;->handler:Landroid/os/Handler;

    iget-object v1, p0, Lorg/love2d/android/PortraitLauncher;->lookForDiscord:Ljava/lang/Runnable;

    invoke-virtual {v0, v1}, Landroid/os/Handler;->removeCallbacks(Ljava/lang/Runnable;)V

    return-void
.end method

.method protected onResume()V
    .locals 2

    invoke-super {p0}, Landroid/app/Activity;->onResume()V

    iget-object v0, p0, Lorg/love2d/android/PortraitLauncher;->handler:Landroid/os/Handler;

    iget-object v1, p0, Lorg/love2d/android/PortraitLauncher;->lookForDiscord:Ljava/lang/Runnable;

    invoke-virtual {v0, v1}, Landroid/os/Handler;->post(Ljava/lang/Runnable;)Z

    return-void
.end method
