# Read by scripts/internal/apply_modules.sh before this file is sourced.
# shellcheck disable=SC2034
SKIPUNZIP=1

# Ported from MinsOS (fd9f5009c, I-233): turning on airplane mode restarted the phone.
#
# The One UI 9 UWB service runs inside system_server and keeps its database in
# /data/uwb (uwb_data_file). The N986N vendor policy only lets platform_app use
# it, so SamsungExtension failed halfway through its constructor, stayed
# registered with a null BigdataManager, and system_server died as soon as
# airplane mode powered the UWB chip off. The donor's two rules for
# system_server are added with the vendor's versioned name.

LOG_STEP_IN "- UWB data folder for system_server"

_C="$WORK_DIR/vendor/etc/selinux/vendor_sepolicy.cil"
_D='(allow system_server_30_0 uwb_data_file (dir (ioctl read write create getattr setattr lock rename open watch watch_reads add_name remove_name reparent search rmdir)))'
_F='(allow system_server_30_0 uwb_data_file (file (ioctl read write create getattr setattr lock append map unlink rename open watch watch_reads)))'

if ! grep -q '^(allow platform_app_30_0 uwb_data_file (dir ' "$_C"; then
    LOGW "- vendor_sepolicy.cil has no platform_app uwb_data_file rule, skipping"
elif grep -q '^(allow system_server_30_0 uwb_data_file ' "$_C"; then
    LOG "- system_server may already use uwb_data_file"
else
    printf '%s\n' "$_D" "$_F" >> "$_C"
    [ "$(grep -cxF -e "$_D" -e "$_F" "$_C")" = 2 ] \
        || ABORT "The two uwb_data_file grants did not land in vendor_sepolicy.cil"
    LOG "- system_server may use /data/uwb (uwb_data_file)"
fi

unset _C _D _F
LOG_STEP_OUT
