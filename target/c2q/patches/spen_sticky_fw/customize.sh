# Read by scripts/internal/apply_modules.sh before this file is sourced.
# shellcheck disable=SC2034
SKIPUNZIP=1

# Ported from MinsOS (55f95f088, I-224): "Couldn't connect your S Pen".
#
# After pairing, the donor AirCommand reads the built-in pen firmware and treats
# any pen at firmware 0x30 (48) or lower as a STICKY pen:
#   BuiltInSpenDriver: readFirmwareVersion : STICKY S-Pen detected. fwVer=48
#   BleSpenConnSetupSeqHelper: onFinish : READ_FIRMWARE_VERSION, result=NOT_SUPPORTED
# then disconnects and retries until it gives up. The Note20 pen reports exactly 48.
#   const/16 vX, 0x30
#   if-gt vY, vX, :cond_N        # vY = parsed firmware version
# The threshold becomes -0x1, so every parsed version is greater and the STICKY
# branch is never taken. The class is found by its log strings, not its
# obfuscated name.

LOG_STEP_IN "- Note20 S Pen firmware check"

_APK="system/priv-app/AirCommand/AirCommand.apk"
if [ ! -f "$WORK_DIR/system/$_APK" ]; then
    LOGW "- $_APK not found, skipping"
else
    DECODE_APK "system" "$_APK" || return 1
    _D="$APKTOOL_DIR/system/${_APK//system\//}"
    _F="$(grep -rlF 'readFirmwareVersion : STICKY S-Pen detected. fwVer=' "$_D"/smali* 2> /dev/null \
        | xargs -r grep -lF '"BuiltInSpenDriver"')"
    [ "$(printf '%s\n' "$_F" | grep -c .)" = "1" ] \
        || ABORT "Not exactly one STICKY S Pen check in AirCommand (found: ${_F:-none})"

    # One "const/16 vX, 0x30" whose next instruction (blank and .line lines
    # skipped) is "if-gt vY, vX, :label". Anything but one match means the code
    # moved and the patch has to be re-derived.
    _N="$(awk '
        match($0, /^[ \t]*const\/16 v[0-9]+, 0x30$/) { split($0, a, /[ ,]+/); reg = a[3]; cand = NR; next }
        cand && /^[ \t]*(\.line [0-9]+)?[ \t]*$/ { next }
        cand { if ($0 ~ ("^[ \t]*if-gt v[0-9]+, " reg ", :")) print cand; cand = 0 }
    ' "$_F")"
    [ "$(printf '%s\n' "$_N" | grep -c .)" = "1" ] \
        || ABORT "STICKY firmware threshold (const/16 0x30 before if-gt) not found exactly once in ${_F#"$_D"/}"
    sed -i "${_N}s/, 0x30\$/, -0x1/" "$_F"
    sed -n "${_N}p" "$_F" | grep -qE 'const/16 v[0-9]+, -0x1$' \
        || ABORT "STICKY firmware threshold not patched in ${_F#"$_D"/}"

    LOG "- ${_F#"$_D"/}: built-in S Pen firmware is no longer checked for STICKY"
fi

unset _APK _D _F _N
LOG_STEP_OUT
