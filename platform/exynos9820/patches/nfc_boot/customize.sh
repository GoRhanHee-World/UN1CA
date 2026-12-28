# shellcheck shell=bash
# shellcheck disable=SC2034
SKIPUNZIP=1

[ "$SOURCE_PLATFORM_SDK_VERSION" -ge 37 ] || return 0

# After every boot SKMSAgent turns NFC on to check the eSE. The eSE can't be
# opened on the S10 series, and then the app never turns NFC off again.
SMALI_PATCH "system" "system/priv-app/SKMSAgent/SKMSAgent.apk" \
    "smali/com/skms/android/agent/eSEStateCheckReceiver.smali" "null" \
    'onReceive(Landroid/content/Context;Landroid/content/Intent;)V' || return 1
