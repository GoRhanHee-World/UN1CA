.class public final Lio/mesalabs/unica/WallpaperColor;
.super Ljava/lang/Object;




# direct methods
.method private constructor <init>()V
    .locals 0

    invoke-direct {p0}, Ljava/lang/Object;-><init>()V

    return-void
.end method

# Returns the colour code of the default wallpaper. It is picked once and stored,
# as the default wallpaper is looked up again on every boot and by several processes.
.method public static get(Landroid/content/Context;)Ljava/lang/String;
    .locals 4

    const-string v3, "lb"

    :try_start_0
    invoke-virtual {p0}, Landroid/content/Context;->getContentResolver()Landroid/content/ContentResolver;

    move-result-object v0

    const-string v1, "unica_wallpaper_color"

    invoke-static {v0, v1}, Landroid/provider/Settings$Global;->getString(Landroid/content/ContentResolver;Ljava/lang/String;)Ljava/lang/String;

    move-result-object v2

    if-eqz v2, :cond_0

    return-object v2

    :cond_0
    invoke-static {}, Lio/mesalabs/unica/WallpaperColor;->pick()Ljava/lang/String;

    move-result-object v2

    invoke-static {v0, v1, v2}, Landroid/provider/Settings$Global;->putString(Landroid/content/ContentResolver;Ljava/lang/String;Ljava/lang/String;)Z

    move-result v0
    :try_end_0
    .catch Ljava/lang/Exception; {:try_start_0 .. :try_end_0} :catch_0

    if-eqz v0, :cond_1

    return-object v2

    :cond_1
    return-object v3

    :catch_0
    move-exception v0

    return-object v3
.end method

# White, violet, light blue, gold or silver
.method private static pick()Ljava/lang/String;
    .locals 3

    const-string v0, "zw,zv,lb,zd,zs"

    const-string v1, ","

    invoke-virtual {v0, v1}, Ljava/lang/String;->split(Ljava/lang/String;)[Ljava/lang/String;

    move-result-object v0

    new-instance v1, Ljava/util/Random;

    invoke-direct {v1}, Ljava/util/Random;-><init>()V

    array-length v2, v0

    invoke-virtual {v1, v2}, Ljava/util/Random;->nextInt(I)I

    move-result v1

    aget-object v0, v0, v1

    return-object v0
.end method
