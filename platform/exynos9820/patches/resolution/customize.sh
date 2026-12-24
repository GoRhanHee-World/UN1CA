if ! $TARGET_COMMON_SUPPORT_DYN_RESOLUTION_CONTROL; then
    LOG "\033[0;33m! Nothing to do\033[0m"
    return 0
fi

APK="system/priv-app/SecSettings/SecSettings.apk"
SMALI="smali_classes3/com/samsung/android/settings/display/ForcedResolution.smali"
UTILS="smali_classes3/com/samsung/android/settings/display/SecDisplayUtils.smali"
METHOD="setDisplayMode(Landroid/content/Context;Ljava/lang/String;Landroid/view/Display;)V"
APPLY="Lcom/samsung/android/settings/display/SecDisplayUtils;->applyForcedDisplayDensity(Landroid/content/Context;I)V"
FORCED="Lcom/samsung/android/settings/display/ForcedResolution;"

DECODE_APK "system" "$APK"
LOG "- Adding \"$SMALI\" to /system/$APK"
EVAL "mkdir -p \"$(dirname "$APKTOOL_DIR/system/priv-app/SecSettings/SecSettings.apk/$SMALI")\""
EVAL "cp -a \"$MODPATH/SecSettings.apk/$SMALI\" \"$APKTOOL_DIR/system/priv-app/SecSettings/SecSettings.apk/$SMALI\""

# The new density is calculated from the forced size, so it must not be cleared first
SMALI_PATCH "system" "$APK" "$UTILS" "replace" "$METHOD" \
    'invoke-interface {v8, v5}, Landroid/view/IWindowManager;->clearForcedDisplaySize(I)V' \
    'nop'
SMALI_PATCH "system" "$APK" "$UTILS" "replace" "$METHOD" \
    "invoke-virtual {p2, v3}, Landroid/view/Display;->setUserPreferredDisplayMode(Landroid/view/Display\$Mode;)V" \
    'nop'
# Keep the target/native ratio (p1) and apply the size together with the density
SMALI_PATCH "system" "$APK" "$UTILS" "replace" "$METHOD" \
    'float-to-int p1, p2' \
    '    move v0, p1\n\n    float-to-int p1, p2'
SMALI_PATCH "system" "$APK" "$UTILS" "replace" "$METHOD" \
    "invoke-static {p0, p1}, $APPLY" \
    "invoke-static {p1, v0}, $FORCED->apply(IF)V"

# "Reset all settings" goes back to FHD+ but uses the native (WQHD+) density
SMALI_PATCH "system" "$APK" \
    "smali/com/android/settings/DisplaySettings\$4.smali" "replace" \
    "resetSettings(Landroid/content/Context;)V" \
    "invoke-static {v0, v2}, $APPLY" \
    "invoke-static {v2}, $FORCED->applyNativeDensity(I)V"

# The initial size is always WQHD+ here, so use the current size where Settings expects it to follow the resolution
DISPLAY_DIR="smali_classes3/com/samsung/android/settings/display"
SMALI_PATCH "system" "$APK" "$DISPLAY_DIR/ScreenResolutionFragment.smali" "replace" "onCreate(Landroid/os/Bundle;)V" \
    'invoke-interface {v2, v0, p1}, Landroid/view/IWindowManager;->getInitialDisplaySize(ILandroid/graphics/Point;)V' \
    'invoke-interface {v2, v0, p1}, Landroid/view/IWindowManager;->getBaseDisplaySize(ILandroid/graphics/Point;)V'
SMALI_PATCH "system" "$APK" "$DISPLAY_DIR/bixbyroutines/ScreenResolutionRoutineActivity.smali" "replace" "onCreate(Landroid/os/Bundle;)V" \
    'invoke-interface {v4, v0, v1}, Landroid/view/IWindowManager;->getInitialDisplaySize(ILandroid/graphics/Point;)V' \
    'invoke-interface {v4, v0, v1}, Landroid/view/IWindowManager;->getBaseDisplaySize(ILandroid/graphics/Point;)V'
SMALI_PATCH "system" "$APK" "$UTILS" "replace" "setDisplayEasyModeDensity(Landroid/content/Context;I)V" \
    'invoke-interface {v2, v3, v1}, Landroid/view/IWindowManager;->getInitialDisplaySize(ILandroid/graphics/Point;)V' \
    'invoke-interface {v2, v3, v1}, Landroid/view/IWindowManager;->getBaseDisplaySize(ILandroid/graphics/Point;)V'

# The panel always boots at WQHD+. Until a resolution is chosen, stock scales it down to FHD+ (size and density),
# but the source leaves this off as its panel switches the mode itself.
SMALI_PATCH "system" "system/framework/services.jar" \
    "smali_classes2/com/android/server/wm/WindowManagerService.smali" "replace" \
    "applyForcedPropertiesForDefaultDisplay()V" \
    'sget-boolean v4, Lcom/samsung/android/rune/CoreRune;->FW_DYNAMIC_RESOLUTION_CONTROL:Z' \
    'const/4 v4, 0x1'
# The forced size is cleared on every boot when no display mode was ever stored, which is always the case here
SMALI_PATCH "system" "system/framework/services.jar" \
    "smali/com/android/server/display/DisplayManagerService\$LocalService.smali" "return" \
    "isLoadedUserPreferredResolution()Z" "true"

unset APK SMALI UTILS METHOD APPLY FORCED DISPLAY_DIR
