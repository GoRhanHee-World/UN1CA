if ! $TARGET_COMMON_SUPPORT_DYN_RESOLUTION_CONTROL; then
    LOG "\033[0;33m! Nothing to do\033[0m"
    return 0
fi

APPLY_PATCH "system" "system/priv-app/SecSettings/SecSettings.apk" \
    "$MODPATH/SecSettings.apk/0001-Switch-the-resolution-with-a-forced-display-size.patch"
APPLY_PATCH "system" "system/framework/services.jar" \
    "$MODPATH/services.jar/0001-Default-to-FHD-and-keep-the-chosen-resolution.patch"
