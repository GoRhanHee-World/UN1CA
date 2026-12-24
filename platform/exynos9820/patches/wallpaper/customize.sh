LOG "- Adding the default wallpaper colour picker to /system/framework/framework.jar"
DECODE_APK "system" "system/framework/framework.jar"
EVAL "cp -a \"$MODPATH/framework.jar/\"* \"$APKTOOL_DIR/system/framework/framework.jar/\""

SMALI_PATCH "system" "system/framework/framework.jar" \
    "smali/android/app/SemWallpaperResourcesInfo.smali" "replace" \
    "getDeviceColorCode()Ljava/lang/String;" \
    'invoke-static {v0}, Landroid/app/WallpaperManager;->getDeviceColor(Landroid/content/Context;)Ljava/lang/String;' \
    'invoke-static {v0}, Lio/mesalabs/unica/WallpaperColor;->get(Landroid/content/Context;)Ljava/lang/String;'
