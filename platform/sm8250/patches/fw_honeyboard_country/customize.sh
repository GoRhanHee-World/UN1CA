# shellcheck shell=bash
# Read by apply_modules.sh before sourcing this file.
# shellcheck disable=SC2034
SKIPUNZIP=1

# From MinsOS af68baf44 (I-208). The keyboard APK itself stays untouched and Samsung-signed.
DECODE_APK "system" "system/framework/framework.jar" || return 1
if LC_ALL=C git apply --check --directory="$APKTOOL_DIR/system/framework/framework.jar" --unsafe-paths "$MODPATH/0001-Hide-the-country-code-from-Samsung-Keyboard.patch" 2> /dev/null; then
    APPLY_PATCH "system" "system/framework/framework.jar" "$MODPATH/0001-Hide-the-country-code-from-Samsung-Keyboard.patch" || return 1
else
    LOGW "0001-Hide-the-country-code-from-Samsung-Keyboard.patch does not fit this donor, leaving framework.jar as is"
fi
