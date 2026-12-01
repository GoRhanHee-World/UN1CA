# shellcheck shell=bash
# Read by apply_modules.sh before sourcing this file.
# shellcheck disable=SC2034
SKIPUNZIP=1

# From MinsOS 2e987892e (I-206).
DECODE_APK "system" "system/framework/services.jar" || return 1
if LC_ALL=C git apply --check --directory="$APKTOOL_DIR/system/framework/services.jar" --unsafe-paths "$MODPATH/0001-Use-the-GMS-location-provider-on-China-CSCs.patch" 2> /dev/null; then
    APPLY_PATCH "system" "system/framework/services.jar" "$MODPATH/0001-Use-the-GMS-location-provider-on-China-CSCs.patch" || return 1
else
    LOGW "0001-Use-the-GMS-location-provider-on-China-CSCs.patch does not fit this donor, leaving services.jar as is"
fi
