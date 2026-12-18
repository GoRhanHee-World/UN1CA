# Read by scripts/internal/apply_modules.sh before this file is sourced.
# shellcheck disable=SC2034
SKIPUNZIP=1

# The stock N986N UWB HAL does not handle ANDROID_SET_COUNTRY_CODE, which the
# One UI 9 UWB service sends; the adapter then stays off (MinsOS I-232). The
# S21 Ultra (p3q, same NXP SR100T) HAL splits into the service and
# uwb_uci.hal.so, which answers the command.

LOG_STEP_IN "- Updating UWB HAL"

DELETE_FROM_WORK_DIR "vendor" "etc/init/nxp-uwb-service.rc"

BLOBS_LIST="
bin/hw/vendor.samsung.hardware.uwb@1.0-service
etc/libuwb-countrycode.conf
etc/libuwb-feature.conf
etc/libuwb-nxp.conf
etc/libuwb-uci.conf
etc/init/init.vendor.uwb.rc
etc/init/vendor.samsung.hardware.uwb@1.0-service.rc
firmware/uwb
lib64/uwb_uci.hal.so
lib64/libmemunreachable.so
"
for blob in $BLOBS_LIST
do
    ADD_TO_WORK_DIR "p3qxxx" "vendor" "$blob"
done

SET_PROP "vendor" "ro.vendor.uwb.feature.chipname" "sr100"

# The donor's FF boot country code assumes its own HAL and turns UWB off.
if [ "$(GET_PROP "product" "ro.boot.uwbcountrycode")" ]; then
    SET_PROP "product" "ro.boot.uwbcountrycode" -d
fi

unset BLOBS_LIST blob
LOG_STEP_OUT
