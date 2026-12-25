# shellcheck shell=bash

SOFTAP_BOOLS="$APKTOOL_DIR/vendor/overlay/SoftapOverlay/SoftapOverlay.apk/res/values/bools.xml"

DECODE_APK "vendor" "overlay/SoftapOverlay/SoftapOverlay.apk" || return 1

LOG "- Disabling automatic channel selection in /vendor/overlay/SoftapOverlay/SoftapOverlay.apk"
EVAL "sed -i \"/config_wifi_softap_acs_supported/s/true/false/\" \"$SOFTAP_BOOLS\"" || return 1
if ! grep -q "config_wifi_softap_acs_supported\">false" "$SOFTAP_BOOLS"; then
    LOGE "config_wifi_softap_acs_supported not found in /vendor/overlay/SoftapOverlay/SoftapOverlay.apk"
    return 1
fi

unset SOFTAP_BOOLS
