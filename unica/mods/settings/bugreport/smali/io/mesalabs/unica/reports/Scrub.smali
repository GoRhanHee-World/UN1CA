.class final Lio/mesalabs/unica/reports/Scrub;
.super Ljava/lang/Object;
.source "Scrub.java"


# static fields
.field private static final CREDENTIAL_BYTES:Ljava/util/regex/Pattern;

.field private static final DIGITS15:Ljava/util/regex/Pattern;

.field private static final EMAIL:Ljava/util/regex/Pattern;

.field private static final HARDWARE_ID:Ljava/util/regex/Pattern;

.field private static final HOST:Ljava/util/regex/Pattern;

.field private static final ICCID:Ljava/util/regex/Pattern;

.field private static final IPV4:Ljava/util/regex/Pattern;

.field private static final IPV6:Ljava/util/regex/Pattern;

.field private static final KERNEL_ID:Ljava/util/regex/Pattern;

.field private static final LATLON:Ljava/util/regex/Pattern;

.field private static final LOCATION:Ljava/util/regex/Pattern;

.field private static final LOGCAT_LINE:Ljava/util/regex/Pattern;

.field private static final MAC:Ljava/util/regex/Pattern;

.field private static final PEM_BEGIN:Ljava/util/regex/Pattern;

.field private static final PEM_END:Ljava/util/regex/Pattern;

.field private static final PEM_MAX_LINES:I = 0x64

.field private static final PEM_MAX_SKIP_LINES:I = 0xc8

.field private static final PHONE:Ljava/util/regex/Pattern;

.field private static final POSSESSIVE:Ljava/util/regex/Pattern;

.field private static final SAMSUNG_SERIAL:Ljava/util/regex/Pattern;

.field private static final SAMSUNG_WIFI:Ljava/util/regex/Pattern;

.field private static final SSID:Ljava/util/regex/Pattern;

.field private static final SSID_HEX:Ljava/util/regex/Pattern;

.field private static final STACK_FRAME:Ljava/util/regex/Pattern;

.field private static final SUBSCRIBER:Ljava/util/regex/Pattern;

.field private static final SYSERR_CAUSE:Ljava/util/regex/Pattern;

.field private static final SYSERR_EXC:Ljava/util/regex/Pattern;

.field private static final SYSERR_KEEP:I = 0x50

.field private static final SYSERR_MAX_GAP_SEC:I = 0xa

.field private static final SYSERR_OTHER_EXC:Ljava/util/regex/Pattern;

.field private static final TOKEN:Ljava/util/regex/Pattern;

.field private static final VERSION_BEFORE:Ljava/util/regex/Pattern;


# instance fields
.field final counts:Ljava/util/Map;
    .annotation system Ldalvik/annotation/Signature;
        value = {
            "Ljava/util/Map<",
            "Ljava/lang/String;",
            "Ljava/lang/Integer;",
            ">;"
        }
    .end annotation
.end field

.field private inPem:Z

.field private final known:Ljava/util/List;
    .annotation system Ldalvik/annotation/Signature;
        value = {
            "Ljava/util/List<",
            "[",
            "Ljava/lang/String;",
            ">;"
        }
    .end annotation
.end field

.field private final names:Ljava/util/Map;
    .annotation system Ldalvik/annotation/Signature;
        value = {
            "Ljava/util/Map<",
            "Ljava/lang/String;",
            "Ljava/util/regex/Pattern;",
            ">;"
        }
    .end annotation
.end field

.field private final next:Ljava/util/Map;
    .annotation system Ldalvik/annotation/Signature;
        value = {
            "Ljava/util/Map<",
            "Ljava/lang/String;",
            "Ljava/lang/Integer;",
            ">;"
        }
    .end annotation
.end field

.field private pemBlockKey:Ljava/lang/String;

.field private pemLines:I

.field private pemLogScope:Ljava/lang/String;

.field private pemSeq:I

.field private pemSkipLines:I

.field private sysErrBlockId:Ljava/lang/String;

.field private sysErrDay:Ljava/lang/String;

.field private sysErrKey:Ljava/lang/String;

.field private sysErrSec:I

.field private sysErrSeq:I

.field private final tags:Ljava/util/Map;
    .annotation system Ldalvik/annotation/Signature;
        value = {
            "Ljava/util/Map<",
            "Ljava/lang/String;",
            "Ljava/lang/String;",
            ">;"
        }
    .end annotation
.end field


# direct methods
.method static constructor <clinit>()V
    .registers 1

    .line 44
    const-string v0, "^(\\s*(?:\\d{4}-)?(\\d{2}-\\d{2})\\s+(\\d{2}):(\\d{2}):(\\d{2})(?:\\.\\d+)?\\s+(\\d+)\\s+(\\d+)\\s+[VDIWEFS]\\s+([^:\\r\\n]+?)\\s*:\\s?)(.*)$"

    invoke-static {v0}, Ljava/util/regex/Pattern;->compile(Ljava/lang/String;)Ljava/util/regex/Pattern;

    move-result-object v0

    sput-object v0, Lio/mesalabs/unica/reports/Scrub;->LOGCAT_LINE:Ljava/util/regex/Pattern;

    .line 46
    const-string v0, "-----BEGIN ([A-Za-z0-9](?:[A-Za-z0-9 _]|-(?!-)){0,63})-----"

    invoke-static {v0}, Ljava/util/regex/Pattern;->compile(Ljava/lang/String;)Ljava/util/regex/Pattern;

    move-result-object v0

    sput-object v0, Lio/mesalabs/unica/reports/Scrub;->PEM_BEGIN:Ljava/util/regex/Pattern;

    .line 47
    const-string v0, "-----END ([A-Za-z0-9](?:[A-Za-z0-9 _]|-(?!-)){0,63})-----"

    invoke-static {v0}, Ljava/util/regex/Pattern;->compile(Ljava/lang/String;)Ljava/util/regex/Pattern;

    move-result-object v0

    sput-object v0, Lio/mesalabs/unica/reports/Scrub;->PEM_END:Ljava/util/regex/Pattern;

    .line 48
    const-string v0, "^(\\s*(?:(?:Caused by|Suppressed):\\s+)?(?:(?:java\\.lang\\.)?IllegalArgumentException|(?:java\\.net\\.)?URISyntaxException)\\s*:\\s*)(.*)$"

    invoke-static {v0}, Ljava/util/regex/Pattern;->compile(Ljava/lang/String;)Ljava/util/regex/Pattern;

    move-result-object v0

    sput-object v0, Lio/mesalabs/unica/reports/Scrub;->SYSERR_EXC:Ljava/util/regex/Pattern;

    .line 50
    const-string v0, "^\\s*(?:Caused by|Suppressed):\\s+.*"

    invoke-static {v0}, Ljava/util/regex/Pattern;->compile(Ljava/lang/String;)Ljava/util/regex/Pattern;

    move-result-object v0

    sput-object v0, Lio/mesalabs/unica/reports/Scrub;->SYSERR_CAUSE:Ljava/util/regex/Pattern;

    .line 51
    const-string v0, "^\\s*[a-z][a-z0-9_]*(?:\\.[A-Za-z0-9_$]+)+(?:Exception|Error)\\s*:.*"

    invoke-static {v0}, Ljava/util/regex/Pattern;->compile(Ljava/lang/String;)Ljava/util/regex/Pattern;

    move-result-object v0

    sput-object v0, Lio/mesalabs/unica/reports/Scrub;->SYSERR_OTHER_EXC:Ljava/util/regex/Pattern;

    .line 53
    const-string v0, "^\\s*(?:at\\s+[A-Za-z0-9_$.<>/-]+\\.[A-Za-z0-9_$.<>-]+\\([^)]*\\)\\s*(?:~?\\[[^\\]]*\\])?|\\.\\.\\.\\s+\\d+\\s+more)\\s*$"

    invoke-static {v0}, Ljava/util/regex/Pattern;->compile(Ljava/lang/String;)Ljava/util/regex/Pattern;

    move-result-object v0

    sput-object v0, Lio/mesalabs/unica/reports/Scrub;->STACK_FRAME:Ljava/util/regex/Pattern;

    .line 75
    const-string v0, "(?<![\\w.+%-])[\\w.+%-]*[A-Za-z][\\w.+%-]*@(?!(?:com|org|net|android|androidx|vendor)\\.)(?:[A-Za-z0-9-]+\\.)+(?i:com|net|org|edu|gov|mil|info|biz|io|co|me|app|dev|ai|(?!so|rc|ko|sh|py|js|gz|xz|bp|mk|pb|db)[a-z]{2})(?![\\w-]|\\.[A-Za-z0-9])"

    invoke-static {v0}, Ljava/util/regex/Pattern;->compile(Ljava/lang/String;)Ljava/util/regex/Pattern;

    move-result-object v0

    sput-object v0, Lio/mesalabs/unica/reports/Scrub;->EMAIL:Ljava/util/regex/Pattern;

    .line 80
    const-string v0, "(?<![\\w.-])[A-Za-z0-9][A-Za-z0-9-]*\\.local(?![\\w-]|\\.[A-Za-z0-9])"

    invoke-static {v0}, Ljava/util/regex/Pattern;->compile(Ljava/lang/String;)Ljava/util/regex/Pattern;

    move-result-object v0

    sput-object v0, Lio/mesalabs/unica/reports/Scrub;->HOST:Ljava/util/regex/Pattern;

    .line 82
    const-string v0, "(?<![0-9A-Fa-f:-])(?:[0-9A-Fa-f]{2}[:-]){5}[0-9A-Fa-f]{2}(?![0-9A-Fa-f:-])"

    invoke-static {v0}, Ljava/util/regex/Pattern;->compile(Ljava/lang/String;)Ljava/util/regex/Pattern;

    move-result-object v0

    sput-object v0, Lio/mesalabs/unica/reports/Scrub;->MAC:Ljava/util/regex/Pattern;

    .line 84
    const-string v0, "(?<![\\w+])(?:\\+\\d{1,3}[ -]?\\d{1,4}[ -]?\\d{3,4}[ -]?\\d{4}|01[016789][ -]?\\d{3,4}[ -]?\\d{4})(?!\\d)"

    invoke-static {v0}, Ljava/util/regex/Pattern;->compile(Ljava/lang/String;)Ljava/util/regex/Pattern;

    move-result-object v0

    sput-object v0, Lio/mesalabs/unica/reports/Scrub;->PHONE:Ljava/util/regex/Pattern;

    .line 87
    const-string v0, "(?:(?<![A-Za-z])|(?<=[a-z])(?=[A-Z]))(?i:(imei|imsi|iccid|meid|msisdn|subscriberid|line1number|phonenumber))([^0-9\\n]{0,20}?)(\\d{6,20})"

    invoke-static {v0}, Ljava/util/regex/Pattern;->compile(Ljava/lang/String;)Ljava/util/regex/Pattern;

    move-result-object v0

    sput-object v0, Lio/mesalabs/unica/reports/Scrub;->SUBSCRIBER:Ljava/util/regex/Pattern;

    .line 91
    const-string v0, "(?<![\\w.])\\d{15}(?![\\w.])"

    invoke-static {v0}, Ljava/util/regex/Pattern;->compile(Ljava/lang/String;)Ljava/util/regex/Pattern;

    move-result-object v0

    sput-object v0, Lio/mesalabs/unica/reports/Scrub;->DIGITS15:Ljava/util/regex/Pattern;

    .line 92
    const-string v0, "(?<!\\d)89\\d{17,18}(?!\\d)"

    invoke-static {v0}, Ljava/util/regex/Pattern;->compile(Ljava/lang/String;)Ljava/util/regex/Pattern;

    move-result-object v0

    sput-object v0, Lio/mesalabs/unica/reports/Scrub;->ICCID:Ljava/util/regex/Pattern;

    .line 93
    const-string v0, "(?i)(\\bssid\\b\"?\\s*[:=]\\s*\"?)([^\"\',\\]\\s<][^\"\',\\]]{0,31}?)(?=[\"\',\\]]|\\s{2}|$)"

    invoke-static {v0}, Ljava/util/regex/Pattern;->compile(Ljava/lang/String;)Ljava/util/regex/Pattern;

    move-result-object v0

    sput-object v0, Lio/mesalabs/unica/reports/Scrub;->SSID:Ljava/util/regex/Pattern;

    .line 96
    const-string v0, "(?i)(\\bssid\\b\"?\\s*[:=]\\s*\"?)([0-9a-f]{8,64})(?![0-9a-f])"

    invoke-static {v0}, Ljava/util/regex/Pattern;->compile(Ljava/lang/String;)Ljava/util/regex/Pattern;

    move-result-object v0

    sput-object v0, Lio/mesalabs/unica/reports/Scrub;->SSID_HEX:Ljava/util/regex/Pattern;

    .line 102
    const-string v0, "\"([^\"<>]{1,32})\"(?=-?(?:WPA_PSK|SAE|NONE|OWE|WEP|WPA_EAP|IEEE8021X|SUITE_B_192|WAPI_PSK|WAPI_CERT|DPP)\\b)"

    invoke-static {v0}, Ljava/util/regex/Pattern;->compile(Ljava/lang/String;)Ljava/util/regex/Pattern;

    move-result-object v0

    sput-object v0, Lio/mesalabs/unica/reports/Scrub;->SAMSUNG_WIFI:Ljava/util/regex/Pattern;

    .line 105
    const-string v0, "(?i)\\b((?:get_?)?(?:own_?)?(?:device_?id|android_?id|gsf_?id|ssaid|guid))\\b[^\\w\\n]{0,4}([0-9a-f-]{16,})"

    invoke-static {v0}, Ljava/util/regex/Pattern;->compile(Ljava/lang/String;)Ljava/util/regex/Pattern;

    move-result-object v0

    sput-object v0, Lio/mesalabs/unica/reports/Scrub;->HARDWARE_ID:Ljava/util/regex/Pattern;

    .line 113
    const-string v0, "(?:^|(?<=[\\s\"\'=:(\\[,>]))([^\\s\"\'<>=:(\\[,]{1,20}?)(?=(?:\uc758|\'s)[\\s_-]+(?:Galaxy|Buds|Watch|Tab|Book|S Pen|Z ?Fold|Z ?Flip|Fold|Flip|Ring|Note|[SAM]\\d{1,2}\\b|PC|TV|Phone|Laptop|iPhone|iPad|AirPods|MacBook|\uac24\ub7ed\uc2dc|\ub178\ud2b8\ubd81|\ud734\ub300\ud3f0|\ud3f0|\ud0dc\ube14\ub9bf|\ud0ed|\uc6cc\uce58|\ubc84\uc988))"

    invoke-static {v0}, Ljava/util/regex/Pattern;->compile(Ljava/lang/String;)Ljava/util/regex/Pattern;

    move-result-object v0

    sput-object v0, Lio/mesalabs/unica/reports/Scrub;->POSSESSIVE:Ljava/util/regex/Pattern;

    .line 116
    const-string v0, "(?i)(?:\\w\\[|\\bv|version:?\\s*[a-z]{0,3})$"

    invoke-static {v0}, Ljava/util/regex/Pattern;->compile(Ljava/lang/String;)Ljava/util/regex/Pattern;

    move-result-object v0

    sput-object v0, Lio/mesalabs/unica/reports/Scrub;->VERSION_BEFORE:Ljava/util/regex/Pattern;

    .line 117
    const-string v0, "(Location\\[\\w+\\s+)(-?\\d{1,3}\\.\\d{3,}),(-?\\d{1,3}\\.\\d{3,})"

    invoke-static {v0}, Ljava/util/regex/Pattern;->compile(Ljava/lang/String;)Ljava/util/regex/Pattern;

    move-result-object v0

    sput-object v0, Lio/mesalabs/unica/reports/Scrub;->LOCATION:Ljava/util/regex/Pattern;

    .line 119
    const-string v0, "(?i)\\b(lat|latitude|lon|lng|longitude)(\\s*[=:]\\s*)(-?\\d{1,3}\\.\\d{3,})"

    invoke-static {v0}, Ljava/util/regex/Pattern;->compile(Ljava/lang/String;)Ljava/util/regex/Pattern;

    move-result-object v0

    sput-object v0, Lio/mesalabs/unica/reports/Scrub;->LATLON:Ljava/util/regex/Pattern;

    .line 121
    const-string v0, "(?<![\\d.])(\\d{1,3})\\.(\\d{1,3})\\.(\\d{1,3})\\.(\\d{1,3})(?![\\d.])"

    invoke-static {v0}, Ljava/util/regex/Pattern;->compile(Ljava/lang/String;)Ljava/util/regex/Pattern;

    move-result-object v0

    sput-object v0, Lio/mesalabs/unica/reports/Scrub;->IPV4:Ljava/util/regex/Pattern;

    .line 123
    const-string v0, "(?<![\\w:])2[0-9a-fA-F]{3}(?::[0-9a-fA-F]{0,4}){3,7}(?![\\w:])"

    invoke-static {v0}, Ljava/util/regex/Pattern;->compile(Ljava/lang/String;)Ljava/util/regex/Pattern;

    move-result-object v0

    sput-object v0, Lio/mesalabs/unica/reports/Scrub;->IPV6:Ljava/util/regex/Pattern;

    .line 125
    const-string v0, "(?<![\\w-])[A-Za-z0-9_-]{120,}(?![\\w-])"

    invoke-static {v0}, Ljava/util/regex/Pattern;->compile(Ljava/lang/String;)Ljava/util/regex/Pattern;

    move-result-object v0

    sput-object v0, Lio/mesalabs/unica/reports/Scrub;->TOKEN:Ljava/util/regex/Pattern;

    .line 126
    const-string v0, "(?<![A-Z0-9])R[0-9][0-9A-Z]{9}(?![A-Z0-9])"

    invoke-static {v0}, Ljava/util/regex/Pattern;->compile(Ljava/lang/String;)Ljava/util/regex/Pattern;

    move-result-object v0

    sput-object v0, Lio/mesalabs/unica/reports/Scrub;->SAMSUNG_SERIAL:Ljava/util/regex/Pattern;

    .line 131
    const-string v0, "(?i)(androidboot\\.(?:serialno|ap_serial|em\\.did|un|prototype_serial)=|\\b(?:serialno|ap_serial)\\s*[=:]\\s*)(0x[0-9a-f]{6,}|[0-9a-z]{6,})"

    invoke-static {v0}, Ljava/util/regex/Pattern;->compile(Ljava/lang/String;)Ljava/util/regex/Pattern;

    move-result-object v0

    sput-object v0, Lio/mesalabs/unica/reports/Scrub;->KERNEL_ID:Ljava/util/regex/Pattern;

    .line 208
    const-string v0, "\\[-?\\d{1,3}(?:, ?-?\\d{1,3}){2,}\\]"

    invoke-static {v0}, Ljava/util/regex/Pattern;->compile(Ljava/lang/String;)Ljava/util/regex/Pattern;

    move-result-object v0

    sput-object v0, Lio/mesalabs/unica/reports/Scrub;->CREDENTIAL_BYTES:Ljava/util/regex/Pattern;

    return-void
.end method

.method constructor <init>()V
    .registers 2

    .line 29
    invoke-direct {p0}, Ljava/lang/Object;-><init>()V

    .line 32
    new-instance v0, Ljava/util/TreeMap;

    invoke-direct {v0}, Ljava/util/TreeMap;-><init>()V

    iput-object v0, p0, Lio/mesalabs/unica/reports/Scrub;->counts:Ljava/util/Map;

    .line 34
    new-instance v0, Ljava/util/ArrayList;

    invoke-direct {v0}, Ljava/util/ArrayList;-><init>()V

    iput-object v0, p0, Lio/mesalabs/unica/reports/Scrub;->known:Ljava/util/List;

    .line 35
    new-instance v0, Ljava/util/HashMap;

    invoke-direct {v0}, Ljava/util/HashMap;-><init>()V

    iput-object v0, p0, Lio/mesalabs/unica/reports/Scrub;->names:Ljava/util/Map;

    .line 36
    new-instance v0, Ljava/util/HashMap;

    invoke-direct {v0}, Ljava/util/HashMap;-><init>()V

    iput-object v0, p0, Lio/mesalabs/unica/reports/Scrub;->tags:Ljava/util/Map;

    .line 37
    new-instance v0, Ljava/util/HashMap;

    invoke-direct {v0}, Ljava/util/HashMap;-><init>()V

    iput-object v0, p0, Lio/mesalabs/unica/reports/Scrub;->next:Ljava/util/Map;

    return-void
.end method

.method private clearPem()V
    .registers 2

    .line 221
    const/4 v0, 0x0

    iput-boolean v0, p0, Lio/mesalabs/unica/reports/Scrub;->inPem:Z

    .line 222
    iput v0, p0, Lio/mesalabs/unica/reports/Scrub;->pemLines:I

    .line 223
    iput v0, p0, Lio/mesalabs/unica/reports/Scrub;->pemSkipLines:I

    .line 224
    const/4 v0, 0x0

    iput-object v0, p0, Lio/mesalabs/unica/reports/Scrub;->pemLogScope:Ljava/lang/String;

    .line 225
    iput-object v0, p0, Lio/mesalabs/unica/reports/Scrub;->pemBlockKey:Ljava/lang/String;

    .line 226
    return-void
.end method

.method private clearSysErr()V
    .registers 3

    .line 229
    const/4 v0, 0x0

    iput-object v0, p0, Lio/mesalabs/unica/reports/Scrub;->sysErrKey:Ljava/lang/String;

    .line 230
    iput-object v0, p0, Lio/mesalabs/unica/reports/Scrub;->sysErrDay:Ljava/lang/String;

    .line 231
    const/4 v1, 0x0

    iput v1, p0, Lio/mesalabs/unica/reports/Scrub;->sysErrSec:I

    .line 232
    iput-object v0, p0, Lio/mesalabs/unica/reports/Scrub;->sysErrBlockId:Ljava/lang/String;

    .line 233
    return-void
.end method

.method static decodePercent(Ljava/lang/String;)Ljava/lang/String;
    .registers 10

    .line 180
    nop

    .line 181
    invoke-virtual {p0}, Ljava/lang/String;->length()I

    move-result v0

    .line 182
    const/4 v1, 0x0

    const/4 v2, 0x0

    move v3, v2

    :goto_8
    if-ge v3, v0, :cond_53

    .line 183
    invoke-virtual {p0, v3}, Ljava/lang/String;->charAt(I)C

    move-result v4

    .line 184
    const/16 v5, 0x25

    if-ne v4, v5, :cond_4b

    add-int/lit8 v5, v3, 0x2

    if-ge v5, v0, :cond_4b

    .line 185
    add-int/lit8 v6, v3, 0x1

    invoke-virtual {p0, v6}, Ljava/lang/String;->charAt(I)C

    move-result v6

    const/16 v7, 0x10

    invoke-static {v6, v7}, Ljava/lang/Character;->digit(CI)I

    move-result v6

    .line 186
    invoke-virtual {p0, v5}, Ljava/lang/String;->charAt(I)C

    move-result v8

    invoke-static {v8, v7}, Ljava/lang/Character;->digit(CI)I

    move-result v7

    .line 187
    mul-int/lit8 v8, v6, 0x10

    add-int/2addr v8, v7

    .line 188
    if-ltz v6, :cond_4b

    if-ltz v7, :cond_4b

    const/16 v6, 0x20

    if-lt v8, v6, :cond_4b

    const/16 v6, 0x7f

    if-ge v8, v6, :cond_4b

    .line 189
    if-nez v1, :cond_44

    .line 190
    new-instance v1, Ljava/lang/StringBuilder;

    invoke-direct {v1, v0}, Ljava/lang/StringBuilder;-><init>(I)V

    invoke-virtual {v1, p0, v2, v3}, Ljava/lang/StringBuilder;->append(Ljava/lang/CharSequence;II)Ljava/lang/StringBuilder;

    move-result-object v1

    .line 192
    :cond_44
    int-to-char v3, v8

    invoke-virtual {v1, v3}, Ljava/lang/StringBuilder;->append(C)Ljava/lang/StringBuilder;

    .line 193
    nop

    .line 194
    move v3, v5

    goto :goto_50

    .line 197
    :cond_4b
    if-eqz v1, :cond_50

    .line 198
    invoke-virtual {v1, v4}, Ljava/lang/StringBuilder;->append(C)Ljava/lang/StringBuilder;

    .line 182
    :cond_50
    :goto_50
    add-int/lit8 v3, v3, 0x1

    goto :goto_8

    .line 201
    :cond_53
    if-nez v1, :cond_56

    goto :goto_5a

    :cond_56
    invoke-virtual {v1}, Ljava/lang/StringBuilder;->toString()Ljava/lang/String;

    move-result-object p0

    :goto_5a
    return-object p0
.end method

.method static dropCredentialBytes(Ljava/lang/String;)Ljava/lang/String;
    .registers 2

    .line 211
    if-nez p0, :cond_4

    const/4 p0, 0x0

    goto :goto_10

    :cond_4
    sget-object v0, Lio/mesalabs/unica/reports/Scrub;->CREDENTIAL_BYTES:Ljava/util/regex/Pattern;

    invoke-virtual {v0, p0}, Ljava/util/regex/Pattern;->matcher(Ljava/lang/CharSequence;)Ljava/util/regex/Matcher;

    move-result-object p0

    const-string v0, "[bytes removed]"

    invoke-virtual {p0, v0}, Ljava/util/regex/Matcher;->replaceAll(Ljava/lang/String;)Ljava/lang/String;

    move-result-object p0

    :goto_10
    return-object p0
.end method

.method static luhn(Ljava/lang/String;)Z
    .registers 8

    .line 612
    nop

    .line 613
    nop

    .line 614
    invoke-virtual {p0}, Ljava/lang/String;->length()I

    move-result v0

    const/4 v1, 0x1

    sub-int/2addr v0, v1

    const/4 v2, 0x0

    move v3, v2

    move v4, v3

    :goto_b
    if-ltz v0, :cond_24

    .line 615
    invoke-virtual {p0, v0}, Ljava/lang/String;->charAt(I)C

    move-result v5

    add-int/lit8 v5, v5, -0x30

    .line 616
    if-eqz v4, :cond_1d

    .line 617
    mul-int/lit8 v5, v5, 0x2

    .line 618
    const/16 v6, 0x9

    if-le v5, v6, :cond_1d

    .line 619
    add-int/lit8 v5, v5, -0x9

    .line 622
    :cond_1d
    add-int/2addr v3, v5

    .line 623
    nop

    .line 614
    xor-int/lit8 v4, v4, 0x1

    add-int/lit8 v0, v0, -0x1

    goto :goto_b

    .line 625
    :cond_24
    rem-int/lit8 v3, v3, 0xa

    if-nez v3, :cond_29

    goto :goto_2a

    :cond_29
    move v1, v2

    :goto_2a
    return v1
.end method

.method static publicIpv4(Ljava/util/regex/Matcher;)Z
    .registers 7

    .line 591
    const/4 v0, 0x4

    new-array v1, v0, [I

    .line 592
    const/4 v2, 0x0

    move v3, v2

    :goto_5
    if-ge v3, v0, :cond_1a

    .line 593
    add-int/lit8 v4, v3, 0x1

    invoke-virtual {p0, v4}, Ljava/util/regex/Matcher;->group(I)Ljava/lang/String;

    move-result-object v5

    invoke-static {v5}, Ljava/lang/Integer;->parseInt(Ljava/lang/String;)I

    move-result v5

    aput v5, v1, v3

    .line 594
    const/16 v3, 0xff

    if-le v5, v3, :cond_18

    .line 595
    return v2

    .line 592
    :cond_18
    move v3, v4

    goto :goto_5

    .line 598
    :cond_1a
    aget p0, v1, v2

    if-eqz p0, :cond_5d

    const/16 v0, 0xa

    if-eq p0, v0, :cond_5d

    const/16 v0, 0x7f

    if-eq p0, v0, :cond_5d

    const/16 v3, 0xe0

    if-lt p0, v3, :cond_2b

    goto :goto_5d

    .line 601
    :cond_2b
    const/16 v3, 0xc0

    const/4 v4, 0x1

    if-ne p0, v3, :cond_36

    aget v3, v1, v4

    const/16 v5, 0xa8

    if-eq v3, v5, :cond_40

    :cond_36
    const/16 v3, 0xa9

    if-ne p0, v3, :cond_41

    aget v3, v1, v4

    const/16 v5, 0xfe

    if-ne v3, v5, :cond_41

    .line 602
    :cond_40
    return v2

    .line 604
    :cond_41
    const/16 v3, 0xac

    if-ne p0, v3, :cond_4f

    aget v3, v1, v4

    const/16 v5, 0x10

    if-lt v3, v5, :cond_4f

    const/16 v5, 0x1f

    if-le v3, v5, :cond_5b

    :cond_4f
    const/16 v3, 0x64

    if-ne p0, v3, :cond_5c

    aget p0, v1, v4

    const/16 v1, 0x40

    if-lt p0, v1, :cond_5c

    if-gt p0, v0, :cond_5c

    .line 605
    :cond_5b
    return v2

    .line 607
    :cond_5c
    return v4

    .line 599
    :cond_5d
    :goto_5d
    return v2
.end method

.method private replace(Ljava/lang/String;Ljava/util/regex/Pattern;Ljava/lang/String;)Ljava/lang/String;
    .registers 5

    .line 499
    invoke-virtual {p2, p1}, Ljava/util/regex/Pattern;->matcher(Ljava/lang/CharSequence;)Ljava/util/regex/Matcher;

    move-result-object p2

    .line 500
    invoke-virtual {p2}, Ljava/util/regex/Matcher;->find()Z

    move-result v0

    if-nez v0, :cond_b

    .line 501
    return-object p1

    .line 503
    :cond_b
    new-instance p1, Ljava/lang/StringBuffer;

    invoke-direct {p1}, Ljava/lang/StringBuffer;-><init>()V

    .line 505
    :cond_10
    invoke-virtual {p2}, Ljava/util/regex/Matcher;->group()Ljava/lang/String;

    move-result-object v0

    invoke-direct {p0, p3, v0}, Lio/mesalabs/unica/reports/Scrub;->tag(Ljava/lang/String;Ljava/lang/String;)Ljava/lang/String;

    move-result-object v0

    invoke-static {v0}, Ljava/util/regex/Matcher;->quoteReplacement(Ljava/lang/String;)Ljava/lang/String;

    move-result-object v0

    invoke-virtual {p2, p1, v0}, Ljava/util/regex/Matcher;->appendReplacement(Ljava/lang/StringBuffer;Ljava/lang/String;)Ljava/util/regex/Matcher;

    .line 506
    invoke-virtual {p2}, Ljava/util/regex/Matcher;->find()Z

    move-result v0

    if-nez v0, :cond_10

    .line 507
    invoke-virtual {p2, p1}, Ljava/util/regex/Matcher;->appendTail(Ljava/lang/StringBuffer;)Ljava/lang/StringBuffer;

    .line 508
    invoke-virtual {p1}, Ljava/lang/StringBuffer;->toString()Ljava/lang/String;

    move-result-object p1

    return-object p1
.end method

.method private replaceGroup(Ljava/lang/String;Ljava/util/regex/Pattern;ILjava/lang/String;)Ljava/lang/String;
    .registers 10

    .line 512
    invoke-virtual {p2, p1}, Ljava/util/regex/Pattern;->matcher(Ljava/lang/CharSequence;)Ljava/util/regex/Matcher;

    move-result-object p2

    .line 513
    invoke-virtual {p2}, Ljava/util/regex/Matcher;->find()Z

    move-result v0

    if-nez v0, :cond_b

    .line 514
    return-object p1

    .line 516
    :cond_b
    new-instance p1, Ljava/lang/StringBuffer;

    invoke-direct {p1}, Ljava/lang/StringBuffer;-><init>()V

    .line 518
    :cond_10
    invoke-virtual {p2}, Ljava/util/regex/Matcher;->group()Ljava/lang/String;

    move-result-object v0

    .line 519
    invoke-virtual {p2, p3}, Ljava/util/regex/Matcher;->start(I)I

    move-result v1

    invoke-virtual {p2}, Ljava/util/regex/Matcher;->start()I

    move-result v2

    sub-int/2addr v1, v2

    .line 520
    invoke-virtual {p2, p3}, Ljava/util/regex/Matcher;->end(I)I

    move-result v2

    invoke-virtual {p2}, Ljava/util/regex/Matcher;->start()I

    move-result v3

    sub-int/2addr v2, v3

    .line 521
    new-instance v3, Ljava/lang/StringBuilder;

    invoke-direct {v3}, Ljava/lang/StringBuilder;-><init>()V

    const/4 v4, 0x0

    invoke-virtual {v0, v4, v1}, Ljava/lang/String;->substring(II)Ljava/lang/String;

    move-result-object v1

    invoke-virtual {v3, v1}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object v1

    invoke-virtual {p2, p3}, Ljava/util/regex/Matcher;->group(I)Ljava/lang/String;

    move-result-object v3

    invoke-direct {p0, p4, v3}, Lio/mesalabs/unica/reports/Scrub;->tag(Ljava/lang/String;Ljava/lang/String;)Ljava/lang/String;

    move-result-object v3

    invoke-virtual {v1, v3}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object v1

    invoke-virtual {v0, v2}, Ljava/lang/String;->substring(I)Ljava/lang/String;

    move-result-object v0

    invoke-virtual {v1, v0}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object v0

    invoke-virtual {v0}, Ljava/lang/StringBuilder;->toString()Ljava/lang/String;

    move-result-object v0

    .line 522
    invoke-static {v0}, Ljava/util/regex/Matcher;->quoteReplacement(Ljava/lang/String;)Ljava/lang/String;

    move-result-object v0

    invoke-virtual {p2, p1, v0}, Ljava/util/regex/Matcher;->appendReplacement(Ljava/lang/StringBuffer;Ljava/lang/String;)Ljava/util/regex/Matcher;

    .line 523
    invoke-virtual {p2}, Ljava/util/regex/Matcher;->find()Z

    move-result v0

    if-nez v0, :cond_10

    .line 524
    invoke-virtual {p2, p1}, Ljava/util/regex/Matcher;->appendTail(Ljava/lang/StringBuffer;)Ljava/lang/StringBuffer;

    .line 525
    invoke-virtual {p1}, Ljava/lang/StringBuffer;->toString()Ljava/lang/String;

    move-result-object p1

    return-object p1
.end method

.method private replaceImei(Ljava/lang/String;)Ljava/lang/String;
    .registers 5

    .line 547
    sget-object v0, Lio/mesalabs/unica/reports/Scrub;->DIGITS15:Ljava/util/regex/Pattern;

    invoke-virtual {v0, p1}, Ljava/util/regex/Pattern;->matcher(Ljava/lang/CharSequence;)Ljava/util/regex/Matcher;

    move-result-object v0

    .line 548
    invoke-virtual {v0}, Ljava/util/regex/Matcher;->find()Z

    move-result v1

    if-nez v1, :cond_d

    .line 549
    return-object p1

    .line 551
    :cond_d
    new-instance p1, Ljava/lang/StringBuffer;

    invoke-direct {p1}, Ljava/lang/StringBuffer;-><init>()V

    .line 553
    :cond_12
    invoke-virtual {v0}, Ljava/util/regex/Matcher;->group()Ljava/lang/String;

    move-result-object v1

    .line 554
    invoke-static {v1}, Lio/mesalabs/unica/reports/Scrub;->luhn(Ljava/lang/String;)Z

    move-result v2

    if-eqz v2, :cond_22

    const-string v2, "IMEI"

    invoke-direct {p0, v2, v1}, Lio/mesalabs/unica/reports/Scrub;->tag(Ljava/lang/String;Ljava/lang/String;)Ljava/lang/String;

    move-result-object v1

    :cond_22
    invoke-static {v1}, Ljava/util/regex/Matcher;->quoteReplacement(Ljava/lang/String;)Ljava/lang/String;

    move-result-object v1

    invoke-virtual {v0, p1, v1}, Ljava/util/regex/Matcher;->appendReplacement(Ljava/lang/StringBuffer;Ljava/lang/String;)Ljava/util/regex/Matcher;

    .line 555
    invoke-virtual {v0}, Ljava/util/regex/Matcher;->find()Z

    move-result v1

    if-nez v1, :cond_12

    .line 556
    invoke-virtual {v0, p1}, Ljava/util/regex/Matcher;->appendTail(Ljava/lang/StringBuffer;)Ljava/lang/StringBuffer;

    .line 557
    invoke-virtual {p1}, Ljava/lang/StringBuffer;->toString()Ljava/lang/String;

    move-result-object p1

    return-object p1
.end method

.method private replaceIpv4(Ljava/lang/String;)Ljava/lang/String;
    .registers 8

    .line 575
    sget-object v0, Lio/mesalabs/unica/reports/Scrub;->IPV4:Ljava/util/regex/Pattern;

    invoke-virtual {v0, p1}, Ljava/util/regex/Pattern;->matcher(Ljava/lang/CharSequence;)Ljava/util/regex/Matcher;

    move-result-object v0

    .line 576
    invoke-virtual {v0}, Ljava/util/regex/Matcher;->find()Z

    move-result v1

    if-nez v1, :cond_d

    .line 577
    return-object p1

    .line 579
    :cond_d
    new-instance v1, Ljava/lang/StringBuffer;

    invoke-direct {v1}, Ljava/lang/StringBuffer;-><init>()V

    .line 581
    :cond_12
    invoke-virtual {v0}, Ljava/util/regex/Matcher;->group()Ljava/lang/String;

    move-result-object v2

    .line 582
    sget-object v3, Lio/mesalabs/unica/reports/Scrub;->VERSION_BEFORE:Ljava/util/regex/Pattern;

    invoke-virtual {v0}, Ljava/util/regex/Matcher;->start()I

    move-result v4

    add-int/lit8 v4, v4, -0x10

    const/4 v5, 0x0

    invoke-static {v5, v4}, Ljava/lang/Math;->max(II)I

    move-result v4

    invoke-virtual {v0}, Ljava/util/regex/Matcher;->start()I

    move-result v5

    invoke-virtual {p1, v4, v5}, Ljava/lang/String;->substring(II)Ljava/lang/String;

    move-result-object v4

    invoke-virtual {v3, v4}, Ljava/util/regex/Pattern;->matcher(Ljava/lang/CharSequence;)Ljava/util/regex/Matcher;

    move-result-object v3

    invoke-virtual {v3}, Ljava/util/regex/Matcher;->find()Z

    move-result v3

    .line 583
    if-nez v3, :cond_41

    invoke-static {v0}, Lio/mesalabs/unica/reports/Scrub;->publicIpv4(Ljava/util/regex/Matcher;)Z

    move-result v3

    if-eqz v3, :cond_41

    const-string v3, "IP"

    invoke-direct {p0, v3, v2}, Lio/mesalabs/unica/reports/Scrub;->tag(Ljava/lang/String;Ljava/lang/String;)Ljava/lang/String;

    move-result-object v2

    :cond_41
    invoke-static {v2}, Ljava/util/regex/Matcher;->quoteReplacement(Ljava/lang/String;)Ljava/lang/String;

    move-result-object v2

    invoke-virtual {v0, v1, v2}, Ljava/util/regex/Matcher;->appendReplacement(Ljava/lang/StringBuffer;Ljava/lang/String;)Ljava/util/regex/Matcher;

    .line 584
    invoke-virtual {v0}, Ljava/util/regex/Matcher;->find()Z

    move-result v2

    if-nez v2, :cond_12

    .line 585
    invoke-virtual {v0, v1}, Ljava/util/regex/Matcher;->appendTail(Ljava/lang/StringBuffer;)Ljava/lang/StringBuffer;

    .line 586
    invoke-virtual {v1}, Ljava/lang/StringBuffer;->toString()Ljava/lang/String;

    move-result-object p1

    return-object p1
.end method

.method private replaceLocation(Ljava/lang/String;)Ljava/lang/String;
    .registers 6

    .line 561
    sget-object v0, Lio/mesalabs/unica/reports/Scrub;->LOCATION:Ljava/util/regex/Pattern;

    invoke-virtual {v0, p1}, Ljava/util/regex/Pattern;->matcher(Ljava/lang/CharSequence;)Ljava/util/regex/Matcher;

    move-result-object v0

    .line 562
    invoke-virtual {v0}, Ljava/util/regex/Matcher;->find()Z

    move-result v1

    if-nez v1, :cond_d

    .line 563
    return-object p1

    .line 565
    :cond_d
    new-instance p1, Ljava/lang/StringBuffer;

    invoke-direct {p1}, Ljava/lang/StringBuffer;-><init>()V

    .line 567
    :cond_12
    new-instance v1, Ljava/lang/StringBuilder;

    invoke-direct {v1}, Ljava/lang/StringBuilder;-><init>()V

    const/4 v2, 0x2

    invoke-virtual {v0, v2}, Ljava/util/regex/Matcher;->group(I)Ljava/lang/String;

    move-result-object v2

    invoke-virtual {v1, v2}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object v1

    const-string v2, ","

    invoke-virtual {v1, v2}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object v1

    const/4 v2, 0x3

    invoke-virtual {v0, v2}, Ljava/util/regex/Matcher;->group(I)Ljava/lang/String;

    move-result-object v2

    invoke-virtual {v1, v2}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object v1

    invoke-virtual {v1}, Ljava/lang/StringBuilder;->toString()Ljava/lang/String;

    move-result-object v1

    const-string v2, "LOCATION"

    invoke-direct {p0, v2, v1}, Lio/mesalabs/unica/reports/Scrub;->tag(Ljava/lang/String;Ljava/lang/String;)Ljava/lang/String;

    move-result-object v1

    .line 568
    new-instance v2, Ljava/lang/StringBuilder;

    invoke-direct {v2}, Ljava/lang/StringBuilder;-><init>()V

    const/4 v3, 0x1

    invoke-virtual {v0, v3}, Ljava/util/regex/Matcher;->group(I)Ljava/lang/String;

    move-result-object v3

    invoke-virtual {v2, v3}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object v2

    invoke-virtual {v2, v1}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object v1

    invoke-virtual {v1}, Ljava/lang/StringBuilder;->toString()Ljava/lang/String;

    move-result-object v1

    invoke-static {v1}, Ljava/util/regex/Matcher;->quoteReplacement(Ljava/lang/String;)Ljava/lang/String;

    move-result-object v1

    invoke-virtual {v0, p1, v1}, Ljava/util/regex/Matcher;->appendReplacement(Ljava/lang/StringBuffer;Ljava/lang/String;)Ljava/util/regex/Matcher;

    .line 569
    invoke-virtual {v0}, Ljava/util/regex/Matcher;->find()Z

    move-result v1

    if-nez v1, :cond_12

    .line 570
    invoke-virtual {v0, p1}, Ljava/util/regex/Matcher;->appendTail(Ljava/lang/StringBuffer;)Ljava/lang/StringBuffer;

    .line 571
    invoke-virtual {p1}, Ljava/lang/StringBuffer;->toString()Ljava/lang/String;

    move-result-object p1

    return-object p1
.end method

.method private replaceMac(Ljava/lang/String;)Ljava/lang/String;
    .registers 7

    .line 529
    sget-object v0, Lio/mesalabs/unica/reports/Scrub;->MAC:Ljava/util/regex/Pattern;

    invoke-virtual {v0, p1}, Ljava/util/regex/Pattern;->matcher(Ljava/lang/CharSequence;)Ljava/util/regex/Matcher;

    move-result-object v0

    .line 530
    invoke-virtual {v0}, Ljava/util/regex/Matcher;->find()Z

    move-result v1

    if-nez v1, :cond_d

    .line 531
    return-object p1

    .line 533
    :cond_d
    new-instance p1, Ljava/lang/StringBuffer;

    invoke-direct {p1}, Ljava/lang/StringBuffer;-><init>()V

    .line 535
    :cond_12
    invoke-virtual {v0}, Ljava/util/regex/Matcher;->group()Ljava/lang/String;

    move-result-object v1

    .line 536
    invoke-virtual {v1}, Ljava/lang/String;->toLowerCase()Ljava/lang/String;

    move-result-object v2

    const/16 v3, 0x2d

    const/16 v4, 0x3a

    invoke-virtual {v2, v3, v4}, Ljava/lang/String;->replace(CC)Ljava/lang/String;

    move-result-object v2

    .line 538
    const-string v3, "00:00:00:00:00:00"

    invoke-virtual {v2, v3}, Ljava/lang/String;->equals(Ljava/lang/Object;)Z

    move-result v3

    if-nez v3, :cond_3d

    const-string v3, "ff:ff:ff:ff:ff:ff"

    invoke-virtual {v2, v3}, Ljava/lang/String;->equals(Ljava/lang/Object;)Z

    move-result v3

    if-nez v3, :cond_3d

    .line 539
    const-string v3, "02:00:00:00:00:00"

    invoke-virtual {v2, v3}, Ljava/lang/String;->equals(Ljava/lang/Object;)Z

    move-result v3

    if-eqz v3, :cond_3b

    goto :goto_3d

    :cond_3b
    const/4 v3, 0x0

    goto :goto_3e

    :cond_3d
    :goto_3d
    const/4 v3, 0x1

    .line 540
    :goto_3e
    if-eqz v3, :cond_41

    goto :goto_47

    :cond_41
    const-string v1, "MAC"

    invoke-direct {p0, v1, v2}, Lio/mesalabs/unica/reports/Scrub;->tag(Ljava/lang/String;Ljava/lang/String;)Ljava/lang/String;

    move-result-object v1

    :goto_47
    invoke-static {v1}, Ljava/util/regex/Matcher;->quoteReplacement(Ljava/lang/String;)Ljava/lang/String;

    move-result-object v1

    invoke-virtual {v0, p1, v1}, Ljava/util/regex/Matcher;->appendReplacement(Ljava/lang/StringBuffer;Ljava/lang/String;)Ljava/util/regex/Matcher;

    .line 541
    invoke-virtual {v0}, Ljava/util/regex/Matcher;->find()Z

    move-result v1

    if-nez v1, :cond_12

    .line 542
    invoke-virtual {v0, p1}, Ljava/util/regex/Matcher;->appendTail(Ljava/lang/StringBuffer;)Ljava/lang/StringBuffer;

    .line 543
    invoke-virtual {p1}, Ljava/lang/StringBuffer;->toString()Ljava/lang/String;

    move-result-object p1

    return-object p1
.end method

.method private scrubPemBegin(Ljava/lang/String;Ljava/lang/String;Ljava/lang/String;Ljava/lang/String;Z)Ljava/lang/String;
    .registers 15

    .line 261
    const-string v0, "-----BEGIN "

    invoke-virtual {p1, v0}, Ljava/lang/String;->indexOf(Ljava/lang/String;)I

    move-result v0

    if-gez v0, :cond_9

    .line 262
    return-object p1

    .line 264
    :cond_9
    sget-object v0, Lio/mesalabs/unica/reports/Scrub;->PEM_BEGIN:Ljava/util/regex/Pattern;

    invoke-virtual {v0, p1}, Ljava/util/regex/Pattern;->matcher(Ljava/lang/CharSequence;)Ljava/util/regex/Matcher;

    move-result-object v0

    .line 265
    invoke-virtual {v0}, Ljava/util/regex/Matcher;->find()Z

    move-result v1

    if-nez v1, :cond_16

    .line 266
    return-object p1

    .line 268
    :cond_16
    new-instance v1, Ljava/lang/StringBuilder;

    invoke-virtual {p1}, Ljava/lang/String;->length()I

    move-result v2

    invoke-direct {v1, v2}, Ljava/lang/StringBuilder;-><init>(I)V

    .line 269
    const/4 v2, 0x0

    move v3, v2

    .line 271
    :goto_21
    invoke-virtual {v0}, Ljava/util/regex/Matcher;->end()I

    move-result v4

    invoke-virtual {v1, p1, v3, v4}, Ljava/lang/StringBuilder;->append(Ljava/lang/CharSequence;II)Ljava/lang/StringBuilder;

    .line 272
    sget-object v3, Lio/mesalabs/unica/reports/Scrub;->PEM_END:Ljava/util/regex/Pattern;

    invoke-virtual {v3, p1}, Ljava/util/regex/Pattern;->matcher(Ljava/lang/CharSequence;)Ljava/util/regex/Matcher;

    move-result-object v3

    .line 273
    invoke-virtual {v0}, Ljava/util/regex/Matcher;->end()I

    move-result v4

    invoke-virtual {v3, v4}, Ljava/util/regex/Matcher;->find(I)Z

    move-result v4

    const-string v5, "pem-"

    const-string v6, "PEM"

    const/4 v7, 0x1

    if-eqz v4, :cond_91

    .line 274
    invoke-virtual {v0}, Ljava/util/regex/Matcher;->end()I

    move-result v4

    invoke-virtual {v3}, Ljava/util/regex/Matcher;->start()I

    move-result v8

    invoke-virtual {p1, v4, v8}, Ljava/lang/String;->substring(II)Ljava/lang/String;

    move-result-object v4

    .line 275
    invoke-virtual {v4}, Ljava/lang/String;->trim()Ljava/lang/String;

    move-result-object v8

    invoke-virtual {v8}, Ljava/lang/String;->isEmpty()Z

    move-result v8

    if-eqz v8, :cond_54

    goto :goto_6e

    :cond_54
    new-instance v4, Ljava/lang/StringBuilder;

    invoke-direct {v4}, Ljava/lang/StringBuilder;-><init>()V

    invoke-virtual {v4, v5}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object v4

    iget v5, p0, Lio/mesalabs/unica/reports/Scrub;->pemSeq:I

    add-int/2addr v5, v7

    iput v5, p0, Lio/mesalabs/unica/reports/Scrub;->pemSeq:I

    invoke-virtual {v4, v5}, Ljava/lang/StringBuilder;->append(I)Ljava/lang/StringBuilder;

    move-result-object v4

    invoke-virtual {v4}, Ljava/lang/StringBuilder;->toString()Ljava/lang/String;

    move-result-object v4

    invoke-direct {p0, v6, v4}, Lio/mesalabs/unica/reports/Scrub;->tag(Ljava/lang/String;Ljava/lang/String;)Ljava/lang/String;

    move-result-object v4

    :goto_6e
    invoke-virtual {v1, v4}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    .line 276
    invoke-virtual {v3}, Ljava/util/regex/Matcher;->start()I

    move-result v4

    invoke-virtual {v3}, Ljava/util/regex/Matcher;->end()I

    move-result v5

    invoke-virtual {v1, p1, v4, v5}, Ljava/lang/StringBuilder;->append(Ljava/lang/CharSequence;II)Ljava/lang/StringBuilder;

    .line 277
    invoke-virtual {v3}, Ljava/util/regex/Matcher;->end()I

    move-result v3

    .line 278
    invoke-virtual {v0, v3}, Ljava/util/regex/Matcher;->find(I)Z

    move-result v4

    if-nez v4, :cond_8f

    .line 279
    invoke-virtual {p1}, Ljava/lang/String;->length()I

    move-result p2

    invoke-virtual {v1, p1, v3, p2}, Ljava/lang/StringBuilder;->append(Ljava/lang/CharSequence;II)Ljava/lang/StringBuilder;

    .line 280
    goto/16 :goto_112

    .line 282
    :cond_8f
    nop

    .line 296
    goto :goto_21

    .line 283
    :cond_91
    invoke-virtual {v0}, Ljava/util/regex/Matcher;->end()I

    move-result v0

    invoke-virtual {p1, v0}, Ljava/lang/String;->substring(I)Ljava/lang/String;

    move-result-object p1

    .line 284
    if-eqz p5, :cond_e9

    .line 285
    iput-boolean v7, p0, Lio/mesalabs/unica/reports/Scrub;->inPem:Z

    .line 286
    iput v2, p0, Lio/mesalabs/unica/reports/Scrub;->pemLines:I

    .line 287
    iput v2, p0, Lio/mesalabs/unica/reports/Scrub;->pemSkipLines:I

    .line 288
    if-eqz p2, :cond_b9

    new-instance p2, Ljava/lang/StringBuilder;

    invoke-direct {p2}, Ljava/lang/StringBuilder;-><init>()V

    invoke-virtual {p2, p3}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object p2

    invoke-virtual {p2, v2}, Ljava/lang/StringBuilder;->append(C)Ljava/lang/StringBuilder;

    move-result-object p2

    invoke-virtual {p2, p4}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object p2

    invoke-virtual {p2}, Ljava/lang/StringBuilder;->toString()Ljava/lang/String;

    move-result-object p2

    goto :goto_ba

    :cond_b9
    const/4 p2, 0x0

    :goto_ba
    iput-object p2, p0, Lio/mesalabs/unica/reports/Scrub;->pemLogScope:Ljava/lang/String;

    .line 289
    new-instance p2, Ljava/lang/StringBuilder;

    invoke-direct {p2}, Ljava/lang/StringBuilder;-><init>()V

    invoke-virtual {p2, v5}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object p2

    iget p3, p0, Lio/mesalabs/unica/reports/Scrub;->pemSeq:I

    add-int/2addr p3, v7

    iput p3, p0, Lio/mesalabs/unica/reports/Scrub;->pemSeq:I

    invoke-virtual {p2, p3}, Ljava/lang/StringBuilder;->append(I)Ljava/lang/StringBuilder;

    move-result-object p2

    invoke-virtual {p2}, Ljava/lang/StringBuilder;->toString()Ljava/lang/String;

    move-result-object p2

    iput-object p2, p0, Lio/mesalabs/unica/reports/Scrub;->pemBlockKey:Ljava/lang/String;

    .line 290
    invoke-virtual {p1}, Ljava/lang/String;->trim()Ljava/lang/String;

    move-result-object p2

    invoke-virtual {p2}, Ljava/lang/String;->isEmpty()Z

    move-result p2

    if-eqz p2, :cond_df

    goto :goto_e5

    :cond_df
    iget-object p1, p0, Lio/mesalabs/unica/reports/Scrub;->pemBlockKey:Ljava/lang/String;

    invoke-direct {p0, v6, p1}, Lio/mesalabs/unica/reports/Scrub;->tag(Ljava/lang/String;Ljava/lang/String;)Ljava/lang/String;

    move-result-object p1

    :goto_e5
    invoke-virtual {v1, p1}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    goto :goto_112

    .line 292
    :cond_e9
    invoke-virtual {p1}, Ljava/lang/String;->trim()Ljava/lang/String;

    move-result-object p2

    invoke-virtual {p2}, Ljava/lang/String;->isEmpty()Z

    move-result p2

    if-eqz p2, :cond_f4

    goto :goto_10e

    :cond_f4
    new-instance p1, Ljava/lang/StringBuilder;

    invoke-direct {p1}, Ljava/lang/StringBuilder;-><init>()V

    invoke-virtual {p1, v5}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object p1

    iget p2, p0, Lio/mesalabs/unica/reports/Scrub;->pemSeq:I

    add-int/2addr p2, v7

    iput p2, p0, Lio/mesalabs/unica/reports/Scrub;->pemSeq:I

    invoke-virtual {p1, p2}, Ljava/lang/StringBuilder;->append(I)Ljava/lang/StringBuilder;

    move-result-object p1

    invoke-virtual {p1}, Ljava/lang/StringBuilder;->toString()Ljava/lang/String;

    move-result-object p1

    invoke-direct {p0, v6, p1}, Lio/mesalabs/unica/reports/Scrub;->tag(Ljava/lang/String;Ljava/lang/String;)Ljava/lang/String;

    move-result-object p1

    :goto_10e
    invoke-virtual {v1, p1}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    .line 294
    nop

    .line 297
    :goto_112
    invoke-virtual {v1}, Ljava/lang/StringBuilder;->toString()Ljava/lang/String;

    move-result-object p1

    return-object p1
.end method

.method private scrubSingleLine(Ljava/lang/String;)Ljava/lang/String;
    .registers 9

    .line 434
    const/16 v0, 0x25

    invoke-virtual {p1, v0}, Ljava/lang/String;->indexOf(I)I

    move-result v0

    if-ltz v0, :cond_c

    .line 435
    invoke-static {p1}, Lio/mesalabs/unica/reports/Scrub;->decodePercent(Ljava/lang/String;)Ljava/lang/String;

    move-result-object p1

    .line 437
    :cond_c
    iget-object v0, p0, Lio/mesalabs/unica/reports/Scrub;->known:Ljava/util/List;

    invoke-interface {v0}, Ljava/util/List;->iterator()Ljava/util/Iterator;

    move-result-object v0

    :goto_12
    invoke-interface {v0}, Ljava/util/Iterator;->hasNext()Z

    move-result v1

    const/4 v2, 0x1

    if-eqz v1, :cond_5f

    invoke-interface {v0}, Ljava/util/Iterator;->next()Ljava/lang/Object;

    move-result-object v1

    check-cast v1, [Ljava/lang/String;

    .line 438
    const/4 v3, 0x0

    aget-object v4, v1, v3

    invoke-virtual {p1, v4}, Ljava/lang/String;->contains(Ljava/lang/CharSequence;)Z

    move-result v4

    if-eqz v4, :cond_5e

    .line 439
    iget-object v4, p0, Lio/mesalabs/unica/reports/Scrub;->names:Ljava/util/Map;

    new-instance v5, Ljava/lang/StringBuilder;

    invoke-direct {v5}, Ljava/lang/StringBuilder;-><init>()V

    aget-object v6, v1, v2

    invoke-virtual {v5, v6}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object v5

    invoke-virtual {v5, v3}, Ljava/lang/StringBuilder;->append(C)Ljava/lang/StringBuilder;

    move-result-object v5

    aget-object v6, v1, v3

    invoke-virtual {v5, v6}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object v5

    invoke-virtual {v5}, Ljava/lang/StringBuilder;->toString()Ljava/lang/String;

    move-result-object v5

    invoke-interface {v4, v5}, Ljava/util/Map;->get(Ljava/lang/Object;)Ljava/lang/Object;

    move-result-object v4

    check-cast v4, Ljava/util/regex/Pattern;

    .line 440
    if-eqz v4, :cond_52

    aget-object v1, v1, v2

    invoke-direct {p0, p1, v4, v1}, Lio/mesalabs/unica/reports/Scrub;->replace(Ljava/lang/String;Ljava/util/regex/Pattern;Ljava/lang/String;)Ljava/lang/String;

    move-result-object p1

    goto :goto_5e

    :cond_52
    aget-object v3, v1, v3

    aget-object v1, v1, v2

    invoke-direct {p0, v1, v3}, Lio/mesalabs/unica/reports/Scrub;->tag(Ljava/lang/String;Ljava/lang/String;)Ljava/lang/String;

    move-result-object v1

    invoke-virtual {p1, v3, v1}, Ljava/lang/String;->replace(Ljava/lang/CharSequence;Ljava/lang/CharSequence;)Ljava/lang/String;

    move-result-object p1

    .line 442
    :cond_5e
    :goto_5e
    goto :goto_12

    .line 443
    :cond_5f
    const/16 v0, 0x40

    invoke-virtual {p1, v0}, Ljava/lang/String;->indexOf(I)I

    move-result v0

    if-ltz v0, :cond_6f

    .line 444
    sget-object v0, Lio/mesalabs/unica/reports/Scrub;->EMAIL:Ljava/util/regex/Pattern;

    const-string v1, "EMAIL"

    invoke-direct {p0, p1, v0, v1}, Lio/mesalabs/unica/reports/Scrub;->replace(Ljava/lang/String;Ljava/util/regex/Pattern;Ljava/lang/String;)Ljava/lang/String;

    move-result-object p1

    .line 446
    :cond_6f
    const-string v0, ".local"

    invoke-virtual {p1, v0}, Ljava/lang/String;->contains(Ljava/lang/CharSequence;)Z

    move-result v0

    if-eqz v0, :cond_7f

    .line 447
    sget-object v0, Lio/mesalabs/unica/reports/Scrub;->HOST:Ljava/util/regex/Pattern;

    const-string v1, "HOST"

    invoke-direct {p0, p1, v0, v1}, Lio/mesalabs/unica/reports/Scrub;->replace(Ljava/lang/String;Ljava/util/regex/Pattern;Ljava/lang/String;)Ljava/lang/String;

    move-result-object p1

    .line 449
    :cond_7f
    const/16 v0, 0x3a

    invoke-virtual {p1, v0}, Ljava/lang/String;->indexOf(I)I

    move-result v1

    if-gez v1, :cond_8f

    const/16 v1, 0x2d

    invoke-virtual {p1, v1}, Ljava/lang/String;->indexOf(I)I

    move-result v1

    if-ltz v1, :cond_93

    .line 450
    :cond_8f
    invoke-direct {p0, p1}, Lio/mesalabs/unica/reports/Scrub;->replaceMac(Ljava/lang/String;)Ljava/lang/String;

    move-result-object p1

    .line 452
    :cond_93
    sget-object v1, Lio/mesalabs/unica/reports/Scrub;->SUBSCRIBER:Ljava/util/regex/Pattern;

    const-string v3, "SUBSCRIBER"

    const/4 v4, 0x3

    invoke-direct {p0, p1, v1, v4, v3}, Lio/mesalabs/unica/reports/Scrub;->replaceGroup(Ljava/lang/String;Ljava/util/regex/Pattern;ILjava/lang/String;)Ljava/lang/String;

    move-result-object p1

    .line 453
    invoke-virtual {p1}, Ljava/lang/String;->length()I

    move-result v1

    const/16 v3, 0x13

    if-lt v1, v3, :cond_b4

    const-string v1, "89"

    invoke-virtual {p1, v1}, Ljava/lang/String;->indexOf(Ljava/lang/String;)I

    move-result v1

    if-ltz v1, :cond_b4

    .line 454
    sget-object v1, Lio/mesalabs/unica/reports/Scrub;->ICCID:Ljava/util/regex/Pattern;

    const-string v3, "ICCID"

    invoke-direct {p0, p1, v1, v3}, Lio/mesalabs/unica/reports/Scrub;->replace(Ljava/lang/String;Ljava/util/regex/Pattern;Ljava/lang/String;)Ljava/lang/String;

    move-result-object p1

    .line 456
    :cond_b4
    invoke-direct {p0, p1}, Lio/mesalabs/unica/reports/Scrub;->replaceImei(Ljava/lang/String;)Ljava/lang/String;

    move-result-object p1

    .line 457
    sget-object v1, Lio/mesalabs/unica/reports/Scrub;->PHONE:Ljava/util/regex/Pattern;

    const-string v3, "PHONE"

    invoke-direct {p0, p1, v1, v3}, Lio/mesalabs/unica/reports/Scrub;->replace(Ljava/lang/String;Ljava/util/regex/Pattern;Ljava/lang/String;)Ljava/lang/String;

    move-result-object p1

    .line 458
    sget-object v1, Lio/mesalabs/unica/reports/Scrub;->SSID_HEX:Ljava/util/regex/Pattern;

    const/4 v3, 0x2

    const-string v5, "SSID"

    invoke-direct {p0, p1, v1, v3, v5}, Lio/mesalabs/unica/reports/Scrub;->replaceGroup(Ljava/lang/String;Ljava/util/regex/Pattern;ILjava/lang/String;)Ljava/lang/String;

    move-result-object p1

    .line 459
    sget-object v1, Lio/mesalabs/unica/reports/Scrub;->SSID:Ljava/util/regex/Pattern;

    invoke-direct {p0, p1, v1, v3, v5}, Lio/mesalabs/unica/reports/Scrub;->replaceGroup(Ljava/lang/String;Ljava/util/regex/Pattern;ILjava/lang/String;)Ljava/lang/String;

    move-result-object p1

    .line 460
    sget-object v1, Lio/mesalabs/unica/reports/Scrub;->SAMSUNG_WIFI:Ljava/util/regex/Pattern;

    invoke-direct {p0, p1, v1, v2, v5}, Lio/mesalabs/unica/reports/Scrub;->replaceGroup(Ljava/lang/String;Ljava/util/regex/Pattern;ILjava/lang/String;)Ljava/lang/String;

    move-result-object p1

    .line 461
    sget-object v1, Lio/mesalabs/unica/reports/Scrub;->HARDWARE_ID:Ljava/util/regex/Pattern;

    const-string v5, "ID"

    invoke-direct {p0, p1, v1, v3, v5}, Lio/mesalabs/unica/reports/Scrub;->replaceGroup(Ljava/lang/String;Ljava/util/regex/Pattern;ILjava/lang/String;)Ljava/lang/String;

    move-result-object p1

    .line 462
    const-string v1, "\uc758"

    invoke-virtual {p1, v1}, Ljava/lang/String;->contains(Ljava/lang/CharSequence;)Z

    move-result v1

    if-nez v1, :cond_ed

    const-string v1, "\'s"

    invoke-virtual {p1, v1}, Ljava/lang/String;->contains(Ljava/lang/CharSequence;)Z

    move-result v1

    if-eqz v1, :cond_f5

    .line 463
    :cond_ed
    sget-object v1, Lio/mesalabs/unica/reports/Scrub;->POSSESSIVE:Ljava/util/regex/Pattern;

    const-string v5, "NAME"

    invoke-direct {p0, p1, v1, v2, v5}, Lio/mesalabs/unica/reports/Scrub;->replaceGroup(Ljava/lang/String;Ljava/util/regex/Pattern;ILjava/lang/String;)Ljava/lang/String;

    move-result-object p1

    .line 465
    :cond_f5
    const-string v1, "Location["

    invoke-virtual {p1, v1}, Ljava/lang/String;->contains(Ljava/lang/CharSequence;)Z

    move-result v1

    if-eqz v1, :cond_101

    .line 466
    invoke-direct {p0, p1}, Lio/mesalabs/unica/reports/Scrub;->replaceLocation(Ljava/lang/String;)Ljava/lang/String;

    move-result-object p1

    .line 468
    :cond_101
    sget-object v1, Lio/mesalabs/unica/reports/Scrub;->LATLON:Ljava/util/regex/Pattern;

    const-string v2, "LOCATION"

    invoke-direct {p0, p1, v1, v4, v2}, Lio/mesalabs/unica/reports/Scrub;->replaceGroup(Ljava/lang/String;Ljava/util/regex/Pattern;ILjava/lang/String;)Ljava/lang/String;

    move-result-object p1

    .line 469
    const/16 v1, 0x2e

    invoke-virtual {p1, v1}, Ljava/lang/String;->indexOf(I)I

    move-result v1

    if-ltz v1, :cond_115

    .line 470
    invoke-direct {p0, p1}, Lio/mesalabs/unica/reports/Scrub;->replaceIpv4(Ljava/lang/String;)Ljava/lang/String;

    move-result-object p1

    .line 472
    :cond_115
    invoke-virtual {p1, v0}, Ljava/lang/String;->indexOf(I)I

    move-result v0

    if-ltz v0, :cond_123

    .line 473
    sget-object v0, Lio/mesalabs/unica/reports/Scrub;->IPV6:Ljava/util/regex/Pattern;

    const-string v1, "IP"

    invoke-direct {p0, p1, v0, v1}, Lio/mesalabs/unica/reports/Scrub;->replace(Ljava/lang/String;Ljava/util/regex/Pattern;Ljava/lang/String;)Ljava/lang/String;

    move-result-object p1

    .line 475
    :cond_123
    invoke-virtual {p1}, Ljava/lang/String;->length()I

    move-result v0

    const/16 v1, 0x78

    if-lt v0, v1, :cond_133

    .line 476
    sget-object v0, Lio/mesalabs/unica/reports/Scrub;->TOKEN:Ljava/util/regex/Pattern;

    const-string v1, "TOKEN"

    invoke-direct {p0, p1, v0, v1}, Lio/mesalabs/unica/reports/Scrub;->replace(Ljava/lang/String;Ljava/util/regex/Pattern;Ljava/lang/String;)Ljava/lang/String;

    move-result-object p1

    .line 478
    :cond_133
    sget-object v0, Lio/mesalabs/unica/reports/Scrub;->KERNEL_ID:Ljava/util/regex/Pattern;

    const-string v1, "SERIAL"

    invoke-direct {p0, p1, v0, v3, v1}, Lio/mesalabs/unica/reports/Scrub;->replaceGroup(Ljava/lang/String;Ljava/util/regex/Pattern;ILjava/lang/String;)Ljava/lang/String;

    move-result-object p1

    .line 479
    const/16 v0, 0x52

    invoke-virtual {p1, v0}, Ljava/lang/String;->indexOf(I)I

    move-result v0

    if-ltz v0, :cond_149

    .line 480
    sget-object v0, Lio/mesalabs/unica/reports/Scrub;->SAMSUNG_SERIAL:Ljava/util/regex/Pattern;

    invoke-direct {p0, p1, v0, v1}, Lio/mesalabs/unica/reports/Scrub;->replace(Ljava/lang/String;Ljava/util/regex/Pattern;Ljava/lang/String;)Ljava/lang/String;

    move-result-object p1

    .line 482
    :cond_149
    return-object p1
.end method

.method private startSysErr(Ljava/lang/String;ILjava/lang/String;Ljava/lang/String;Ljava/util/regex/Matcher;)Ljava/lang/String;
    .registers 9

    .line 244
    const/4 v0, 0x1

    invoke-virtual {p5, v0}, Ljava/util/regex/Matcher;->group(I)Ljava/lang/String;

    move-result-object v1

    .line 245
    const/4 v2, 0x2

    invoke-virtual {p5, v2}, Ljava/util/regex/Matcher;->group(I)Ljava/lang/String;

    move-result-object p5

    .line 246
    new-instance v2, Ljava/lang/StringBuilder;

    invoke-direct {v2}, Ljava/lang/StringBuilder;-><init>()V

    invoke-virtual {v2, p3}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object p3

    const/4 v2, 0x0

    invoke-virtual {p3, v2}, Ljava/lang/StringBuilder;->append(C)Ljava/lang/StringBuilder;

    move-result-object p3

    invoke-virtual {p3, p4}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object p3

    invoke-virtual {p3}, Ljava/lang/StringBuilder;->toString()Ljava/lang/String;

    move-result-object p3

    iput-object p3, p0, Lio/mesalabs/unica/reports/Scrub;->sysErrKey:Ljava/lang/String;

    .line 247
    iput-object p1, p0, Lio/mesalabs/unica/reports/Scrub;->sysErrDay:Ljava/lang/String;

    .line 248
    iput p2, p0, Lio/mesalabs/unica/reports/Scrub;->sysErrSec:I

    .line 249
    new-instance p1, Ljava/lang/StringBuilder;

    invoke-direct {p1}, Ljava/lang/StringBuilder;-><init>()V

    const-string p2, "syserr-"

    invoke-virtual {p1, p2}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object p1

    iget p2, p0, Lio/mesalabs/unica/reports/Scrub;->sysErrSeq:I

    add-int/2addr p2, v0

    iput p2, p0, Lio/mesalabs/unica/reports/Scrub;->sysErrSeq:I

    invoke-virtual {p1, p2}, Ljava/lang/StringBuilder;->append(I)Ljava/lang/StringBuilder;

    move-result-object p1

    invoke-virtual {p1}, Ljava/lang/StringBuilder;->toString()Ljava/lang/String;

    move-result-object p1

    iput-object p1, p0, Lio/mesalabs/unica/reports/Scrub;->sysErrBlockId:Ljava/lang/String;

    .line 250
    invoke-virtual {p5}, Ljava/lang/String;->length()I

    move-result p1

    const/16 p2, 0x50

    if-le p1, p2, :cond_7d

    .line 251
    nop

    .line 252
    invoke-virtual {p5, p2}, Ljava/lang/String;->charAt(I)C

    move-result p1

    invoke-static {p1}, Ljava/lang/Character;->isLowSurrogate(C)Z

    move-result p1

    if-eqz p1, :cond_55

    .line 253
    const/16 p2, 0x4f

    .line 255
    :cond_55
    new-instance p1, Ljava/lang/StringBuilder;

    invoke-direct {p1}, Ljava/lang/StringBuilder;-><init>()V

    invoke-virtual {p1, v1}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object p1

    invoke-virtual {p5, v2, p2}, Ljava/lang/String;->substring(II)Ljava/lang/String;

    move-result-object p2

    invoke-virtual {p1, p2}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object p1

    const-string p2, "... "

    invoke-virtual {p1, p2}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object p1

    const-string p2, "TEXT"

    iget-object p3, p0, Lio/mesalabs/unica/reports/Scrub;->sysErrBlockId:Ljava/lang/String;

    invoke-direct {p0, p2, p3}, Lio/mesalabs/unica/reports/Scrub;->tag(Ljava/lang/String;Ljava/lang/String;)Ljava/lang/String;

    move-result-object p2

    invoke-virtual {p1, p2}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object p1

    invoke-virtual {p1}, Ljava/lang/StringBuilder;->toString()Ljava/lang/String;

    move-result-object p1

    return-object p1

    .line 257
    :cond_7d
    new-instance p1, Ljava/lang/StringBuilder;

    invoke-direct {p1}, Ljava/lang/StringBuilder;-><init>()V

    invoke-virtual {p1, v1}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object p1

    invoke-virtual {p1, p5}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object p1

    invoke-virtual {p1}, Ljava/lang/StringBuilder;->toString()Ljava/lang/String;

    move-result-object p1

    return-object p1
.end method

.method private tag(Ljava/lang/String;Ljava/lang/String;)Ljava/lang/String;
    .registers 7

    .line 486
    new-instance v0, Ljava/lang/StringBuilder;

    invoke-direct {v0}, Ljava/lang/StringBuilder;-><init>()V

    invoke-virtual {v0, p1}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object v0

    const/4 v1, 0x0

    .line 494
    invoke-static {v1}, Ljava/lang/Integer;->valueOf(I)Ljava/lang/Integer;

    move-result-object v2

    .line 486
    invoke-virtual {v0, v1}, Ljava/lang/StringBuilder;->append(C)Ljava/lang/StringBuilder;

    move-result-object v0

    invoke-virtual {v0, p2}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object p2

    invoke-virtual {p2}, Ljava/lang/StringBuilder;->toString()Ljava/lang/String;

    move-result-object p2

    .line 487
    iget-object v0, p0, Lio/mesalabs/unica/reports/Scrub;->tags:Ljava/util/Map;

    invoke-interface {v0, p2}, Ljava/util/Map;->get(Ljava/lang/Object;)Ljava/lang/Object;

    move-result-object v0

    check-cast v0, Ljava/lang/String;

    .line 488
    if-nez v0, :cond_63

    .line 489
    iget-object v0, p0, Lio/mesalabs/unica/reports/Scrub;->next:Ljava/util/Map;

    invoke-interface {v0, p1, v2}, Ljava/util/Map;->getOrDefault(Ljava/lang/Object;Ljava/lang/Object;)Ljava/lang/Object;

    move-result-object v0

    check-cast v0, Ljava/lang/Integer;

    invoke-virtual {v0}, Ljava/lang/Integer;->intValue()I

    move-result v0

    add-int/lit8 v0, v0, 0x1

    .line 490
    iget-object v1, p0, Lio/mesalabs/unica/reports/Scrub;->next:Ljava/util/Map;

    invoke-static {v0}, Ljava/lang/Integer;->valueOf(I)Ljava/lang/Integer;

    move-result-object v3

    invoke-interface {v1, p1, v3}, Ljava/util/Map;->put(Ljava/lang/Object;Ljava/lang/Object;)Ljava/lang/Object;

    .line 491
    new-instance v1, Ljava/lang/StringBuilder;

    invoke-direct {v1}, Ljava/lang/StringBuilder;-><init>()V

    const-string v3, "<"

    invoke-virtual {v1, v3}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object v1

    invoke-virtual {v1, p1}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object v1

    const-string v3, "-"

    invoke-virtual {v1, v3}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object v1

    invoke-virtual {v1, v0}, Ljava/lang/StringBuilder;->append(I)Ljava/lang/StringBuilder;

    move-result-object v0

    const-string v1, ">"

    invoke-virtual {v0, v1}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object v0

    invoke-virtual {v0}, Ljava/lang/StringBuilder;->toString()Ljava/lang/String;

    move-result-object v0

    .line 492
    iget-object v1, p0, Lio/mesalabs/unica/reports/Scrub;->tags:Ljava/util/Map;

    invoke-interface {v1, p2, v0}, Ljava/util/Map;->put(Ljava/lang/Object;Ljava/lang/Object;)Ljava/lang/Object;

    .line 494
    :cond_63
    iget-object p2, p0, Lio/mesalabs/unica/reports/Scrub;->counts:Ljava/util/Map;

    invoke-interface {p2, p1, v2}, Ljava/util/Map;->getOrDefault(Ljava/lang/Object;Ljava/lang/Object;)Ljava/lang/Object;

    move-result-object v1

    check-cast v1, Ljava/lang/Integer;

    invoke-virtual {v1}, Ljava/lang/Integer;->intValue()I

    move-result v1

    add-int/lit8 v1, v1, 0x1

    invoke-static {v1}, Ljava/lang/Integer;->valueOf(I)Ljava/lang/Integer;

    move-result-object v1

    invoke-interface {p2, p1, v1}, Ljava/util/Map;->put(Ljava/lang/Object;Ljava/lang/Object;)Ljava/lang/Object;

    .line 495
    return-object v0
.end method

.method private static withinSec(Ljava/lang/String;ILjava/lang/String;II)Z
    .registers 6

    .line 236
    invoke-virtual {p0, p2}, Ljava/lang/String;->equals(Ljava/lang/Object;)Z

    move-result p0

    const/4 p2, 0x1

    const/4 v0, 0x0

    if-eqz p0, :cond_14

    .line 237
    if-lt p3, p1, :cond_e

    sub-int/2addr p3, p1

    if-gt p3, p4, :cond_12

    goto :goto_11

    :cond_e
    sub-int/2addr p1, p3

    if-gt p1, p4, :cond_12

    :goto_11
    goto :goto_13

    :cond_12
    move p2, v0

    :goto_13
    return p2

    .line 239
    :cond_14
    const p0, 0x15180

    add-int/2addr p3, p0

    sub-int/2addr p3, p1

    .line 240
    if-ltz p3, :cond_1e

    if-gt p3, p4, :cond_1e

    goto :goto_1f

    :cond_1e
    move p2, v0

    :goto_1f
    return p2
.end method


# virtual methods
.method addKnown(Ljava/lang/String;Ljava/lang/String;)V
    .registers 5

    .line 137
    if-nez p2, :cond_3

    .line 138
    return-void

    .line 140
    :cond_3
    invoke-virtual {p2}, Ljava/lang/String;->trim()Ljava/lang/String;

    move-result-object p2

    .line 141
    invoke-virtual {p2}, Ljava/lang/String;->length()I

    move-result v0

    const/4 v1, 0x4

    if-ge v0, v1, :cond_f

    .line 142
    return-void

    .line 144
    :cond_f
    iget-object v0, p0, Lio/mesalabs/unica/reports/Scrub;->known:Ljava/util/List;

    filled-new-array {p2, p1}, [Ljava/lang/String;

    move-result-object p1

    invoke-interface {v0, p1}, Ljava/util/List;->add(Ljava/lang/Object;)Z

    .line 147
    iget-object p1, p0, Lio/mesalabs/unica/reports/Scrub;->known:Ljava/util/List;

    new-instance p2, Lio/mesalabs/unica/reports/Scrub$1;

    invoke-direct {p2, p0}, Lio/mesalabs/unica/reports/Scrub$1;-><init>(Lio/mesalabs/unica/reports/Scrub;)V

    invoke-static {p1, p2}, Ljava/util/Collections;->sort(Ljava/util/List;Ljava/util/Comparator;)V

    .line 153
    return-void
.end method

.method addKnownName(Ljava/lang/String;Ljava/lang/String;)V
    .registers 15

    .line 161
    if-eqz p2, :cond_a7

    invoke-virtual {p2}, Ljava/lang/String;->trim()Ljava/lang/String;

    move-result-object v0

    invoke-virtual {v0}, Ljava/lang/String;->length()I

    move-result v0

    const/4 v1, 0x4

    if-ge v0, v1, :cond_f

    goto/16 :goto_a7

    .line 164
    :cond_f
    invoke-virtual {p2}, Ljava/lang/String;->trim()Ljava/lang/String;

    move-result-object p2

    .line 165
    iget-object v0, p0, Lio/mesalabs/unica/reports/Scrub;->names:Ljava/util/Map;

    new-instance v1, Ljava/lang/StringBuilder;

    invoke-direct {v1}, Ljava/lang/StringBuilder;-><init>()V

    invoke-virtual {v1, p1}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object v1

    const/4 v2, 0x0

    invoke-virtual {v1, v2}, Ljava/lang/StringBuilder;->append(C)Ljava/lang/StringBuilder;

    move-result-object v1

    invoke-virtual {v1, p2}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object v1

    invoke-virtual {v1}, Ljava/lang/StringBuilder;->toString()Ljava/lang/String;

    move-result-object v1

    new-instance v3, Ljava/lang/StringBuilder;

    invoke-direct {v3}, Ljava/lang/StringBuilder;-><init>()V

    const-string v4, "(?<![\\w.])"

    invoke-virtual {v3, v4}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object v3

    invoke-static {p2}, Ljava/util/regex/Pattern;->quote(Ljava/lang/String;)Ljava/lang/String;

    move-result-object v5

    invoke-virtual {v3, v5}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object v3

    const-string v5, "(?!\\w)"

    invoke-virtual {v3, v5}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object v3

    invoke-virtual {v3}, Ljava/lang/StringBuilder;->toString()Ljava/lang/String;

    move-result-object v3

    invoke-static {v3}, Ljava/util/regex/Pattern;->compile(Ljava/lang/String;)Ljava/util/regex/Pattern;

    move-result-object v3

    invoke-interface {v0, v1, v3}, Ljava/util/Map;->put(Ljava/lang/Object;Ljava/lang/Object;)Ljava/lang/Object;

    .line 166
    invoke-virtual {p0, p1, p2}, Lio/mesalabs/unica/reports/Scrub;->addKnown(Ljava/lang/String;Ljava/lang/String;)V

    .line 169
    const/16 v0, 0x20

    invoke-virtual {p2, v0}, Ljava/lang/String;->indexOf(I)I

    move-result v1

    if-ltz v1, :cond_a6

    .line 170
    const/4 v1, 0x2

    new-array v3, v1, [C

    fill-array-data v3, :array_a8

    move v6, v2

    :goto_61
    if-ge v6, v1, :cond_a6

    aget-char v7, v3, v6

    .line 171
    invoke-virtual {p2, v0, v7}, Ljava/lang/String;->replace(CC)Ljava/lang/String;

    move-result-object v7

    .line 172
    iget-object v8, p0, Lio/mesalabs/unica/reports/Scrub;->names:Ljava/util/Map;

    new-instance v9, Ljava/lang/StringBuilder;

    invoke-direct {v9}, Ljava/lang/StringBuilder;-><init>()V

    invoke-virtual {v9, p1}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object v9

    invoke-virtual {v9, v2}, Ljava/lang/StringBuilder;->append(C)Ljava/lang/StringBuilder;

    move-result-object v9

    invoke-virtual {v9, v7}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object v9

    invoke-virtual {v9}, Ljava/lang/StringBuilder;->toString()Ljava/lang/String;

    move-result-object v9

    new-instance v10, Ljava/lang/StringBuilder;

    invoke-direct {v10}, Ljava/lang/StringBuilder;-><init>()V

    invoke-virtual {v10, v4}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object v10

    invoke-static {v7}, Ljava/util/regex/Pattern;->quote(Ljava/lang/String;)Ljava/lang/String;

    move-result-object v11

    invoke-virtual {v10, v11}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object v10

    invoke-virtual {v10, v5}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object v10

    invoke-virtual {v10}, Ljava/lang/StringBuilder;->toString()Ljava/lang/String;

    move-result-object v10

    invoke-static {v10}, Ljava/util/regex/Pattern;->compile(Ljava/lang/String;)Ljava/util/regex/Pattern;

    move-result-object v10

    invoke-interface {v8, v9, v10}, Ljava/util/Map;->put(Ljava/lang/Object;Ljava/lang/Object;)Ljava/lang/Object;

    .line 173
    invoke-virtual {p0, p1, v7}, Lio/mesalabs/unica/reports/Scrub;->addKnown(Ljava/lang/String;Ljava/lang/String;)V

    .line 170
    add-int/lit8 v6, v6, 0x1

    goto :goto_61

    .line 176
    :cond_a6
    return-void

    .line 162
    :cond_a7
    :goto_a7
    return-void

    :array_a8
    .array-data 2
        0x2ds
        0x5fs
    .end array-data
.end method

.method resetBlock()V
    .registers 1

    .line 216
    invoke-direct {p0}, Lio/mesalabs/unica/reports/Scrub;->clearPem()V

    .line 217
    invoke-direct {p0}, Lio/mesalabs/unica/reports/Scrub;->clearSysErr()V

    .line 218
    return-void
.end method

.method scrub(Ljava/lang/String;)Ljava/lang/String;
    .registers 19

    .line 322
    move-object/from16 v6, p0

    move-object/from16 v0, p1

    if-eqz v0, :cond_2a8

    invoke-virtual/range {p1 .. p1}, Ljava/lang/String;->isEmpty()Z

    move-result v1

    if-eqz v1, :cond_e

    goto/16 :goto_2a8

    .line 325
    :cond_e
    sget-object v1, Lio/mesalabs/unica/reports/Scrub;->LOGCAT_LINE:Ljava/util/regex/Pattern;

    invoke-virtual {v1, v0}, Ljava/util/regex/Pattern;->matcher(Ljava/lang/CharSequence;)Ljava/util/regex/Matcher;

    move-result-object v1

    .line 326
    nop

    .line 327
    nop

    .line 328
    nop

    .line 329
    nop

    .line 330
    nop

    .line 331
    nop

    .line 332
    nop

    .line 333
    invoke-virtual {v1}, Ljava/util/regex/Matcher;->matches()Z

    move-result v2

    const/4 v7, 0x1

    const/4 v8, 0x0

    if-eqz v2, :cond_6a

    .line 334
    invoke-virtual {v1, v7}, Ljava/util/regex/Matcher;->group(I)Ljava/lang/String;

    move-result-object v2

    .line 335
    const/4 v3, 0x2

    invoke-virtual {v1, v3}, Ljava/util/regex/Matcher;->group(I)Ljava/lang/String;

    move-result-object v3

    .line 336
    const/4 v4, 0x3

    invoke-virtual {v1, v4}, Ljava/util/regex/Matcher;->group(I)Ljava/lang/String;

    move-result-object v4

    invoke-static {v4}, Ljava/lang/Integer;->parseInt(Ljava/lang/String;)I

    move-result v4

    mul-int/lit16 v4, v4, 0xe10

    .line 337
    const/4 v5, 0x4

    invoke-virtual {v1, v5}, Ljava/util/regex/Matcher;->group(I)Ljava/lang/String;

    move-result-object v5

    invoke-static {v5}, Ljava/lang/Integer;->parseInt(Ljava/lang/String;)I

    move-result v5

    mul-int/lit8 v5, v5, 0x3c

    add-int/2addr v4, v5

    .line 338
    const/4 v5, 0x5

    invoke-virtual {v1, v5}, Ljava/util/regex/Matcher;->group(I)Ljava/lang/String;

    move-result-object v5

    invoke-static {v5}, Ljava/lang/Integer;->parseInt(Ljava/lang/String;)I

    move-result v5

    add-int/2addr v4, v5

    .line 339
    const/4 v5, 0x6

    invoke-virtual {v1, v5}, Ljava/util/regex/Matcher;->group(I)Ljava/lang/String;

    move-result-object v5

    .line 340
    const/4 v9, 0x7

    invoke-virtual {v1, v9}, Ljava/util/regex/Matcher;->group(I)Ljava/lang/String;

    move-result-object v9

    .line 341
    const/16 v10, 0x8

    invoke-virtual {v1, v10}, Ljava/util/regex/Matcher;->group(I)Ljava/lang/String;

    move-result-object v10

    .line 342
    const/16 v11, 0x9

    invoke-virtual {v1, v11}, Ljava/util/regex/Matcher;->group(I)Ljava/lang/String;

    move-result-object v1

    move v11, v4

    move-object v12, v5

    move-object v14, v9

    move-object v13, v10

    move-object v10, v2

    move-object v9, v3

    goto :goto_72

    .line 333
    :cond_6a
    const/4 v2, 0x0

    move-object v1, v0

    move-object v9, v2

    move-object v10, v9

    move-object v12, v10

    move-object v13, v12

    move-object v14, v13

    move v11, v8

    .line 345
    :goto_72
    nop

    .line 346
    nop

    .line 347
    iget-object v2, v6, Lio/mesalabs/unica/reports/Scrub;->sysErrKey:Ljava/lang/String;

    const-string v15, "System.err"

    if-eqz v2, :cond_129

    .line 348
    if-nez v10, :cond_81

    .line 349
    invoke-direct/range {p0 .. p0}, Lio/mesalabs/unica/reports/Scrub;->clearSysErr()V

    goto/16 :goto_129

    .line 350
    :cond_81
    invoke-virtual {v15, v13}, Ljava/lang/String;->equals(Ljava/lang/Object;)Z

    move-result v2

    if-eqz v2, :cond_129

    new-instance v2, Ljava/lang/StringBuilder;

    invoke-direct {v2}, Ljava/lang/StringBuilder;-><init>()V

    invoke-virtual {v2, v12}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object v2

    invoke-virtual {v2, v8}, Ljava/lang/StringBuilder;->append(C)Ljava/lang/StringBuilder;

    move-result-object v2

    invoke-virtual {v2, v14}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object v2

    invoke-virtual {v2}, Ljava/lang/StringBuilder;->toString()Ljava/lang/String;

    move-result-object v2

    iget-object v3, v6, Lio/mesalabs/unica/reports/Scrub;->sysErrKey:Ljava/lang/String;

    invoke-virtual {v2, v3}, Ljava/lang/String;->equals(Ljava/lang/Object;)Z

    move-result v2

    if-eqz v2, :cond_129

    .line 351
    iget-object v2, v6, Lio/mesalabs/unica/reports/Scrub;->sysErrDay:Ljava/lang/String;

    iget v3, v6, Lio/mesalabs/unica/reports/Scrub;->sysErrSec:I

    const/16 v4, 0xa

    invoke-static {v2, v3, v9, v11, v4}, Lio/mesalabs/unica/reports/Scrub;->withinSec(Ljava/lang/String;ILjava/lang/String;II)Z

    move-result v2

    if-nez v2, :cond_b5

    .line 352
    invoke-direct/range {p0 .. p0}, Lio/mesalabs/unica/reports/Scrub;->clearSysErr()V

    goto/16 :goto_129

    .line 354
    :cond_b5
    nop

    .line 355
    sget-object v2, Lio/mesalabs/unica/reports/Scrub;->SYSERR_EXC:Ljava/util/regex/Pattern;

    invoke-virtual {v2, v1}, Ljava/util/regex/Pattern;->matcher(Ljava/lang/CharSequence;)Ljava/util/regex/Matcher;

    move-result-object v5

    .line 356
    invoke-virtual {v5}, Ljava/util/regex/Matcher;->matches()Z

    move-result v2

    if-eqz v2, :cond_e0

    .line 357
    move-object/from16 v0, p0

    move-object v1, v9

    move v2, v11

    move-object v3, v12

    move-object v4, v14

    invoke-direct/range {v0 .. v5}, Lio/mesalabs/unica/reports/Scrub;->startSysErr(Ljava/lang/String;ILjava/lang/String;Ljava/lang/String;Ljava/util/regex/Matcher;)Ljava/lang/String;

    move-result-object v1

    .line 358
    new-instance v0, Ljava/lang/StringBuilder;

    invoke-direct {v0}, Ljava/lang/StringBuilder;-><init>()V

    invoke-virtual {v0, v10}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object v0

    invoke-virtual {v0, v1}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object v0

    invoke-virtual {v0}, Ljava/lang/StringBuilder;->toString()Ljava/lang/String;

    move-result-object v0

    .line 359
    move v2, v7

    move v3, v8

    goto :goto_12b

    .line 360
    :cond_e0
    sget-object v2, Lio/mesalabs/unica/reports/Scrub;->STACK_FRAME:Ljava/util/regex/Pattern;

    invoke-virtual {v2, v1}, Ljava/util/regex/Pattern;->matcher(Ljava/lang/CharSequence;)Ljava/util/regex/Matcher;

    move-result-object v2

    invoke-virtual {v2}, Ljava/util/regex/Matcher;->matches()Z

    move-result v2

    if-nez v2, :cond_123

    sget-object v2, Lio/mesalabs/unica/reports/Scrub;->SYSERR_CAUSE:Ljava/util/regex/Pattern;

    .line 361
    invoke-virtual {v2, v1}, Ljava/util/regex/Pattern;->matcher(Ljava/lang/CharSequence;)Ljava/util/regex/Matcher;

    move-result-object v2

    invoke-virtual {v2}, Ljava/util/regex/Matcher;->matches()Z

    move-result v2

    if-nez v2, :cond_123

    sget-object v2, Lio/mesalabs/unica/reports/Scrub;->SYSERR_OTHER_EXC:Ljava/util/regex/Pattern;

    .line 362
    invoke-virtual {v2, v1}, Ljava/util/regex/Pattern;->matcher(Ljava/lang/CharSequence;)Ljava/util/regex/Matcher;

    move-result-object v2

    invoke-virtual {v2}, Ljava/util/regex/Matcher;->matches()Z

    move-result v2

    if-eqz v2, :cond_105

    goto :goto_123

    .line 365
    :cond_105
    iput-object v9, v6, Lio/mesalabs/unica/reports/Scrub;->sysErrDay:Ljava/lang/String;

    .line 366
    iput v11, v6, Lio/mesalabs/unica/reports/Scrub;->sysErrSec:I

    .line 367
    new-instance v0, Ljava/lang/StringBuilder;

    invoke-direct {v0}, Ljava/lang/StringBuilder;-><init>()V

    invoke-virtual {v0, v10}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object v0

    const-string v1, "TEXT"

    iget-object v2, v6, Lio/mesalabs/unica/reports/Scrub;->sysErrBlockId:Ljava/lang/String;

    invoke-direct {v6, v1, v2}, Lio/mesalabs/unica/reports/Scrub;->tag(Ljava/lang/String;Ljava/lang/String;)Ljava/lang/String;

    move-result-object v1

    invoke-virtual {v0, v1}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object v0

    invoke-virtual {v0}, Ljava/lang/StringBuilder;->toString()Ljava/lang/String;

    move-result-object v0

    return-object v0

    .line 363
    :cond_123
    :goto_123
    invoke-direct/range {p0 .. p0}, Lio/mesalabs/unica/reports/Scrub;->clearSysErr()V

    move v2, v7

    move v3, v2

    goto :goto_12b

    .line 372
    :cond_129
    :goto_129
    move v3, v7

    move v2, v8

    :goto_12b
    if-nez v2, :cond_161

    invoke-virtual {v15, v13}, Ljava/lang/String;->equals(Ljava/lang/Object;)Z

    move-result v2

    if-eqz v2, :cond_161

    .line 373
    sget-object v2, Lio/mesalabs/unica/reports/Scrub;->SYSERR_EXC:Ljava/util/regex/Pattern;

    invoke-virtual {v2, v1}, Ljava/util/regex/Pattern;->matcher(Ljava/lang/CharSequence;)Ljava/util/regex/Matcher;

    move-result-object v5

    .line 374
    invoke-virtual {v5}, Ljava/util/regex/Matcher;->matches()Z

    move-result v2

    if-eqz v2, :cond_161

    .line 375
    move-object/from16 v0, p0

    move-object v1, v9

    move v2, v11

    move-object v3, v12

    move-object v4, v14

    invoke-direct/range {v0 .. v5}, Lio/mesalabs/unica/reports/Scrub;->startSysErr(Ljava/lang/String;ILjava/lang/String;Ljava/lang/String;Ljava/util/regex/Matcher;)Ljava/lang/String;

    move-result-object v0

    .line 376
    new-instance v1, Ljava/lang/StringBuilder;

    invoke-direct {v1}, Ljava/lang/StringBuilder;-><init>()V

    invoke-virtual {v1, v10}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object v1

    invoke-virtual {v1, v0}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object v1

    invoke-virtual {v1}, Ljava/lang/StringBuilder;->toString()Ljava/lang/String;

    move-result-object v1

    .line 377
    move v5, v8

    move-object/from16 v16, v1

    move-object v1, v0

    move-object/from16 v0, v16

    goto :goto_162

    .line 381
    :cond_161
    move v5, v3

    :goto_162
    iget-boolean v2, v6, Lio/mesalabs/unica/reports/Scrub;->inPem:Z

    if-eqz v2, :cond_1b3

    .line 382
    iget-object v2, v6, Lio/mesalabs/unica/reports/Scrub;->pemLogScope:Ljava/lang/String;

    if-eqz v2, :cond_19e

    .line 383
    if-nez v10, :cond_170

    .line 384
    invoke-direct/range {p0 .. p0}, Lio/mesalabs/unica/reports/Scrub;->clearPem()V

    goto :goto_1b3

    .line 385
    :cond_170
    new-instance v2, Ljava/lang/StringBuilder;

    invoke-direct {v2}, Ljava/lang/StringBuilder;-><init>()V

    invoke-virtual {v2, v12}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object v2

    invoke-virtual {v2, v8}, Ljava/lang/StringBuilder;->append(C)Ljava/lang/StringBuilder;

    move-result-object v2

    invoke-virtual {v2, v13}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object v2

    invoke-virtual {v2}, Ljava/lang/StringBuilder;->toString()Ljava/lang/String;

    move-result-object v2

    iget-object v3, v6, Lio/mesalabs/unica/reports/Scrub;->pemLogScope:Ljava/lang/String;

    invoke-virtual {v2, v3}, Ljava/lang/String;->equals(Ljava/lang/Object;)Z

    move-result v2

    if-nez v2, :cond_1b3

    .line 386
    iget v1, v6, Lio/mesalabs/unica/reports/Scrub;->pemSkipLines:I

    add-int/2addr v1, v7

    iput v1, v6, Lio/mesalabs/unica/reports/Scrub;->pemSkipLines:I

    .line 387
    const/16 v2, 0xc8

    if-lt v1, v2, :cond_199

    .line 388
    invoke-direct/range {p0 .. p0}, Lio/mesalabs/unica/reports/Scrub;->clearPem()V

    .line 390
    :cond_199
    invoke-direct {v6, v0}, Lio/mesalabs/unica/reports/Scrub;->scrubSingleLine(Ljava/lang/String;)Ljava/lang/String;

    move-result-object v0

    return-object v0

    .line 392
    :cond_19e
    if-nez v10, :cond_1b0

    const-string v2, "===== "

    invoke-virtual {v1, v2}, Ljava/lang/String;->startsWith(Ljava/lang/String;)Z

    move-result v2

    if-nez v2, :cond_1b0

    const-string v2, "*** *** ***"

    invoke-virtual {v1, v2}, Ljava/lang/String;->startsWith(Ljava/lang/String;)Z

    move-result v2

    if-eqz v2, :cond_1b3

    .line 393
    :cond_1b0
    invoke-direct/range {p0 .. p0}, Lio/mesalabs/unica/reports/Scrub;->clearPem()V

    .line 396
    :cond_1b3
    :goto_1b3
    iget-boolean v2, v6, Lio/mesalabs/unica/reports/Scrub;->inPem:Z

    const-string v9, ""

    if-eqz v2, :cond_27d

    .line 397
    sget-object v2, Lio/mesalabs/unica/reports/Scrub;->PEM_END:Ljava/util/regex/Pattern;

    invoke-virtual {v2, v1}, Ljava/util/regex/Pattern;->matcher(Ljava/lang/CharSequence;)Ljava/util/regex/Matcher;

    move-result-object v2

    .line 398
    invoke-virtual {v2}, Ljava/util/regex/Matcher;->find()Z

    move-result v3

    const-string v4, "PEM"

    if-eqz v3, :cond_21f

    .line 399
    invoke-virtual {v2}, Ljava/util/regex/Matcher;->start()I

    move-result v0

    invoke-virtual {v1, v8, v0}, Ljava/lang/String;->substring(II)Ljava/lang/String;

    move-result-object v0

    .line 400
    invoke-virtual {v2}, Ljava/util/regex/Matcher;->start()I

    move-result v2

    invoke-virtual {v1, v2}, Ljava/lang/String;->substring(I)Ljava/lang/String;

    move-result-object v1

    .line 401
    iget-object v2, v6, Lio/mesalabs/unica/reports/Scrub;->pemBlockKey:Ljava/lang/String;

    .line 402
    invoke-direct/range {p0 .. p0}, Lio/mesalabs/unica/reports/Scrub;->clearPem()V

    .line 403
    new-instance v3, Ljava/lang/StringBuilder;

    invoke-direct {v3}, Ljava/lang/StringBuilder;-><init>()V

    invoke-virtual {v0}, Ljava/lang/String;->trim()Ljava/lang/String;

    move-result-object v7

    invoke-virtual {v7}, Ljava/lang/String;->isEmpty()Z

    move-result v7

    if-eqz v7, :cond_1ec

    goto :goto_1f0

    :cond_1ec
    invoke-direct {v6, v4, v2}, Lio/mesalabs/unica/reports/Scrub;->tag(Ljava/lang/String;Ljava/lang/String;)Ljava/lang/String;

    move-result-object v0

    :goto_1f0
    invoke-virtual {v3, v0}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object v0

    invoke-virtual {v0, v1}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object v0

    invoke-virtual {v0}, Ljava/lang/StringBuilder;->toString()Ljava/lang/String;

    move-result-object v1

    .line 404
    move-object/from16 v0, p0

    move-object v2, v10

    move-object v3, v12

    move-object v4, v13

    invoke-direct/range {v0 .. v5}, Lio/mesalabs/unica/reports/Scrub;->scrubPemBegin(Ljava/lang/String;Ljava/lang/String;Ljava/lang/String;Ljava/lang/String;Z)Ljava/lang/String;

    move-result-object v0

    .line 405
    new-instance v1, Ljava/lang/StringBuilder;

    invoke-direct {v1}, Ljava/lang/StringBuilder;-><init>()V

    if-eqz v10, :cond_20d

    goto :goto_20e

    :cond_20d
    move-object v10, v9

    :goto_20e
    invoke-virtual {v1, v10}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object v1

    invoke-virtual {v1, v0}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object v0

    invoke-virtual {v0}, Ljava/lang/StringBuilder;->toString()Ljava/lang/String;

    move-result-object v0

    .line 406
    invoke-direct {v6, v0}, Lio/mesalabs/unica/reports/Scrub;->scrubSingleLine(Ljava/lang/String;)Ljava/lang/String;

    move-result-object v0

    return-object v0

    .line 408
    :cond_21f
    sget-object v2, Lio/mesalabs/unica/reports/Scrub;->PEM_BEGIN:Ljava/util/regex/Pattern;

    invoke-virtual {v2, v1}, Ljava/util/regex/Pattern;->matcher(Ljava/lang/CharSequence;)Ljava/util/regex/Matcher;

    move-result-object v2

    invoke-virtual {v2}, Ljava/util/regex/Matcher;->find()Z

    move-result v2

    if-nez v2, :cond_27a

    sget-object v2, Lio/mesalabs/unica/reports/Scrub;->STACK_FRAME:Ljava/util/regex/Pattern;

    .line 409
    invoke-virtual {v2, v1}, Ljava/util/regex/Pattern;->matcher(Ljava/lang/CharSequence;)Ljava/util/regex/Matcher;

    move-result-object v2

    invoke-virtual {v2}, Ljava/util/regex/Matcher;->matches()Z

    move-result v2

    if-nez v2, :cond_27a

    sget-object v2, Lio/mesalabs/unica/reports/Scrub;->SYSERR_CAUSE:Ljava/util/regex/Pattern;

    .line 410
    invoke-virtual {v2, v1}, Ljava/util/regex/Pattern;->matcher(Ljava/lang/CharSequence;)Ljava/util/regex/Matcher;

    move-result-object v2

    invoke-virtual {v2}, Ljava/util/regex/Matcher;->matches()Z

    move-result v2

    if-nez v2, :cond_27a

    iget v2, v6, Lio/mesalabs/unica/reports/Scrub;->pemLines:I

    const/16 v3, 0x64

    if-lt v2, v3, :cond_24a

    goto :goto_27a

    .line 414
    :cond_24a
    add-int/2addr v2, v7

    iput v2, v6, Lio/mesalabs/unica/reports/Scrub;->pemLines:I

    .line 415
    iget-object v2, v6, Lio/mesalabs/unica/reports/Scrub;->pemLogScope:Ljava/lang/String;

    if-eqz v2, :cond_253

    .line 416
    iput v8, v6, Lio/mesalabs/unica/reports/Scrub;->pemSkipLines:I

    .line 418
    :cond_253
    invoke-virtual {v1}, Ljava/lang/String;->trim()Ljava/lang/String;

    move-result-object v1

    invoke-virtual {v1}, Ljava/lang/String;->isEmpty()Z

    move-result v1

    if-eqz v1, :cond_25e

    goto :goto_279

    :cond_25e
    new-instance v0, Ljava/lang/StringBuilder;

    invoke-direct {v0}, Ljava/lang/StringBuilder;-><init>()V

    if-eqz v10, :cond_266

    goto :goto_267

    :cond_266
    move-object v10, v9

    :goto_267
    invoke-virtual {v0, v10}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object v0

    iget-object v1, v6, Lio/mesalabs/unica/reports/Scrub;->pemBlockKey:Ljava/lang/String;

    invoke-direct {v6, v4, v1}, Lio/mesalabs/unica/reports/Scrub;->tag(Ljava/lang/String;Ljava/lang/String;)Ljava/lang/String;

    move-result-object v1

    invoke-virtual {v0, v1}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object v0

    invoke-virtual {v0}, Ljava/lang/StringBuilder;->toString()Ljava/lang/String;

    move-result-object v0

    :goto_279
    return-object v0

    .line 412
    :cond_27a
    :goto_27a
    invoke-direct/range {p0 .. p0}, Lio/mesalabs/unica/reports/Scrub;->clearPem()V

    .line 422
    :cond_27d
    const-string v2, "-----BEGIN "

    invoke-virtual {v1, v2}, Ljava/lang/String;->indexOf(Ljava/lang/String;)I

    move-result v2

    if-ltz v2, :cond_2a3

    .line 423
    move-object/from16 v0, p0

    move-object v2, v10

    move-object v3, v12

    move-object v4, v13

    invoke-direct/range {v0 .. v5}, Lio/mesalabs/unica/reports/Scrub;->scrubPemBegin(Ljava/lang/String;Ljava/lang/String;Ljava/lang/String;Ljava/lang/String;Z)Ljava/lang/String;

    move-result-object v0

    .line 424
    new-instance v1, Ljava/lang/StringBuilder;

    invoke-direct {v1}, Ljava/lang/StringBuilder;-><init>()V

    if-eqz v10, :cond_296

    goto :goto_297

    :cond_296
    move-object v10, v9

    :goto_297
    invoke-virtual {v1, v10}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object v1

    invoke-virtual {v1, v0}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object v0

    invoke-virtual {v0}, Ljava/lang/StringBuilder;->toString()Ljava/lang/String;

    move-result-object v0

    .line 426
    :cond_2a3
    invoke-direct {v6, v0}, Lio/mesalabs/unica/reports/Scrub;->scrubSingleLine(Ljava/lang/String;)Ljava/lang/String;

    move-result-object v0

    return-object v0

    .line 323
    :cond_2a8
    :goto_2a8
    return-object v0
.end method

.method scrubLines(Ljava/lang/String;)Ljava/lang/String;
    .registers 6

    .line 302
    if-eqz p1, :cond_41

    invoke-virtual {p1}, Ljava/lang/String;->isEmpty()Z

    move-result v0

    if-nez v0, :cond_41

    const/16 v0, 0xa

    invoke-virtual {p1, v0}, Ljava/lang/String;->indexOf(I)I

    move-result v1

    if-gez v1, :cond_11

    goto :goto_41

    .line 308
    :cond_11
    invoke-virtual {p0}, Lio/mesalabs/unica/reports/Scrub;->resetBlock()V

    .line 309
    const-string v1, "\n"

    const/4 v2, -0x1

    invoke-virtual {p1, v1, v2}, Ljava/lang/String;->split(Ljava/lang/String;I)[Ljava/lang/String;

    move-result-object v1

    .line 310
    new-instance v2, Ljava/lang/StringBuilder;

    invoke-virtual {p1}, Ljava/lang/String;->length()I

    move-result p1

    invoke-direct {v2, p1}, Ljava/lang/StringBuilder;-><init>(I)V

    .line 311
    const/4 p1, 0x0

    :goto_25
    array-length v3, v1

    if-ge p1, v3, :cond_39

    .line 312
    if-lez p1, :cond_2d

    .line 313
    invoke-virtual {v2, v0}, Ljava/lang/StringBuilder;->append(C)Ljava/lang/StringBuilder;

    .line 315
    :cond_2d
    aget-object v3, v1, p1

    invoke-virtual {p0, v3}, Lio/mesalabs/unica/reports/Scrub;->scrub(Ljava/lang/String;)Ljava/lang/String;

    move-result-object v3

    invoke-virtual {v2, v3}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    .line 311
    add-int/lit8 p1, p1, 0x1

    goto :goto_25

    .line 317
    :cond_39
    invoke-virtual {p0}, Lio/mesalabs/unica/reports/Scrub;->resetBlock()V

    .line 318
    invoke-virtual {v2}, Ljava/lang/StringBuilder;->toString()Ljava/lang/String;

    move-result-object p1

    return-object p1

    .line 303
    :cond_41
    :goto_41
    invoke-virtual {p0}, Lio/mesalabs/unica/reports/Scrub;->resetBlock()V

    .line 304
    invoke-virtual {p0, p1}, Lio/mesalabs/unica/reports/Scrub;->scrub(Ljava/lang/String;)Ljava/lang/String;

    move-result-object p1

    .line 305
    invoke-virtual {p0}, Lio/mesalabs/unica/reports/Scrub;->resetBlock()V

    .line 306
    return-object p1
.end method
