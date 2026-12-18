# Read by scripts/internal/apply_modules.sh before this file is sourced.
# shellcheck disable=SC2034
SKIPUNZIP=1

# Ported from MinsOS (303479ea8): S Pen attached at 100 percent, phone on battery.
#
# When the pen's 1-minute START charge ends it reports DISCHARGING and Battery:100
# over BLE. The BLE driver calls every listener with (new level, old level)
# without comparing them, and the charge controller (BleSpenGenericChargeController)
# re-arms on every report: a 60 s wakelock, then STOP + START and another minute
# of charging, forever (about 100 times an hour).
#
# Three instructions at the top of the listener return on an unchanged report of
# 100. A level that moves, attaching the pen, a BLE reconnect, the charger and the
# temperature cut-off still re-arm exactly as before.
#
# The obfuscated class and method move with every AirCommand build, so both are
# found here: the one class holding the log line and the controller's tag, and in
# it the (<device>;II)V method that logs the line. p2/p3 are new/old level.

LOG_STEP_IN "- S Pen 100% top-off loop"

_APK="system/priv-app/AirCommand/AirCommand.apk"
_ANCHOR='const-string v0, "onBatteryLevelChanged : "'
if [ ! -f "$WORK_DIR/system/$_APK" ]; then
    LOGW "- $_APK not found, skipping"
else
    DECODE_APK "system" "$_APK" || return 1
    _D="$APKTOOL_DIR/system/${_APK//system\//}"
    _EP="$(grep -rlF '"onBatteryLevelChanged : "' "$_D"/smali* 2> /dev/null \
        | xargs -r grep -lF '"BleSpenGenericChargeController"')"
    [ "$(printf '%s\n' "$_EP" | grep -c .)" = "1" ] \
        || ABORT "Not exactly one S Pen charge-controller class in AirCommand (found: ${_EP:-none})"
    _SMALI="${_EP#"$_D"/}"
    _METHOD="$(awk -v A="$_ANCHOR" '/^\.method/ {m = $NF} index($0, A) {print m; exit}' "$_EP")"
    printf '%s' "$_METHOD" | grep -qE '^[A-Za-z0-9_$]+\(L[^;]+;II\)V$' \
        || ABORT "The S Pen level callback in $_SMALI is not (<device>;II)V any more: ${_METHOD:-none}"
    LOG "- Charge controller: $_SMALI $_METHOD"

    SMALI_PATCH "system" "$_APK" "$_SMALI" "replace" \
        "$_METHOD" \
        "$_ANCHOR" \
        "    if-ne p2, p3, :unica_level_changed\n\n    const/16 v0, 0x64\n\n    if-ne p2, v0, :unica_level_changed\n\n    return-void\n\n    :unica_level_changed\n    $_ANCHOR" \
        || return 1

    # SMALI_PATCH may return 0 on a missing line; assert on the file instead.
    [ "$(grep -c ':unica_level_changed' "$_EP")" = "3" ] \
        || ABORT "100 -> 100 guard not applied - the S Pen top-off loop would ship"
    LOG "- S Pen charge controller no longer re-arms on an unchanged 100% report"
fi

unset _APK _ANCHOR _D _EP _SMALI _METHOD
LOG_STEP_OUT
