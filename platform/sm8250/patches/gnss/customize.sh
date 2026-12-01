if [ "$SOURCE_PLATFORM_SDK_VERSION" -ge 37 ]; then
    LOG_STEP_IN "- Removing the unsupported AIDL GNSS companion"
    # SM8250 uses the target HIDL GNSS HAL. The donor companion waits for
    # vendor.qti.gnss.ILocAidlGnss/default, which this vendor does not provide.
    DELETE_FROM_WORK_DIR "system_ext" "bin/loc_sys_service"
    DELETE_FROM_WORK_DIR "system_ext" "etc/init/loc_sys_service.rc"
    LOG_STEP_OUT
fi

# From MinsOS 7e6e7e8bf (I-210): loc_launcher cannot give xtra-daemon its groups without these capabilities, so the
# GPS assistance data never downloads.
_RC="$WORK_DIR/vendor/etc/init/hw/init.qcom.rc"
_BLK="$(awk '/^service loc_launcher /{on=1} on&&/^[[:space:]]*$/{exit} on' "$_RC")"
if [ "$_BLK" ] && ! grep -q "capabilities" <<< "$_BLK"; then
    LOG "- Allowing loc_launcher to set the groups of xtra-daemon"
    sed -i '/^service loc_launcher /a\    capabilities SETUID SETGID' "$_RC"
fi
unset _RC _BLK
