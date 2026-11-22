# The S10 never had a face HAL in the vendor. The stock system runs faced and BioFaceService against the
# trusted app in /vendor/tee, and both are gone in One UI 9.
# shellcheck disable=SC2034
SKIPUNZIP=1

LOG_STEP_IN "- Adding stock face recognition service"
ADD_TO_WORK_DIR "$TARGET_FIRMWARE" "system" "system/bin/faced" 0 2000 755 "u:object_r:faced_exec:s0"
ADD_TO_WORK_DIR "$TARGET_FIRMWARE" "system" "system/etc/init/faced.rc" 0 0 644 "u:object_r:system_file:s0"
ADD_TO_WORK_DIR "$TARGET_FIRMWARE" "system" "system/etc/permissions/biofaceservice.xml" 0 0 644 "u:object_r:system_file:s0"
ADD_TO_WORK_DIR "$TARGET_FIRMWARE" "system" "system/lib64/hw/face.default.so" 0 0 644 "u:object_r:system_lib_file:s0"
ADD_TO_WORK_DIR "$TARGET_FIRMWARE" "system" "system/lib64/libsecfr_engine.so" 0 0 644 "u:object_r:system_lib_file:s0"
ADD_TO_WORK_DIR "$TARGET_FIRMWARE" "system" "system/lib64/libsecfr_model.so" 0 0 644 "u:object_r:system_lib_file:s0"
ADD_TO_WORK_DIR "$TARGET_FIRMWARE" "system" "system/lib64/libteecl.so" 0 0 644 "u:object_r:system_lib_file:s0"
ADD_TO_WORK_DIR "$TARGET_FIRMWARE" "system" "system/priv-app/BioFaceService/BioFaceService.apk" 0 0 644 "u:object_r:system_file:s0"

# Stock libFaceService with its Android 12 libutils and libstagefright_foundation under their own names.
# libface_shim maps the old BufferQueue layout to the current libgui.
for FACE_LIB in libFaceService libface_shim libstagefright_foundation_face libutils_face; do
    ADD_TO_WORK_DIR "$MODPATH/files" "system" "system/lib64/$FACE_LIB.so" 0 0 644 "u:object_r:system_lib_file:s0"
done

FACE_ALLOWLIST="$WORK_DIR/system/system/etc/sysconfig/allowed-system-preload-apps.xml"
if [ -f "$FACE_ALLOWLIST" ] && ! grep -q "com.samsung.android.bio.face.service" "$FACE_ALLOWLIST"; then
    EVAL "sed -i 's|</config>|\t<allowed-system-preload package=\"com.samsung.android.bio.face.service\"/>\n</config>|' \"$FACE_ALLOWLIST\""
fi

if $TARGET_OS_BUILD_SYSTEM_EXT_PARTITION; then
    FACE_SEPOLICY="$WORK_DIR/system_ext/etc/selinux/system_ext_sepolicy.cil"
else
    FACE_SEPOLICY="$WORK_DIR/system/system/system_ext/etc/selinux/system_ext_sepolicy.cil"
fi
if [ ! -f "$FACE_SEPOLICY" ]; then
    ABORT "Missing system_ext policy: $FACE_SEPOLICY"
    return 1
fi
if ! grep -q '^;; UN1CA face unlock' "$FACE_SEPOLICY"; then
    EVAL "cat \"$MODPATH/files/face_unlock.cil\" >> \"$FACE_SEPOLICY\"" || return 1
fi
LOG_STEP_OUT

# The side fingerprint patch replaces this app with the one of the A26. Use it from the start, otherwise that
# patch goes on the already decoded app of the source.
if [[ "$TARGET_FINGERPRINT_CONFIG_SENSOR" == *"side"* ]]; then
    ADD_TO_WORK_DIR "a26xxx" "system" "system/priv-app/BiometricSetting/BiometricSetting.apk" 0 0 644 "u:object_r:system_file:s0"
fi

# Name the stock animations around the camera hole like the One UI 9 face screen looks them up
LOG "- Adding stock camera hole animations to BiometricSetting.apk"
DECODE_APK "system" "system/priv-app/BiometricSetting/BiometricSetting.apk"
FACE_STOCK_APK="$FW_DIR/$(cut -d "/" -f 1 <<< "$TARGET_FIRMWARE")_$(cut -d "/" -f 2 <<< "$TARGET_FIRMWARE")/system/system/priv-app/BiometricSetting/BiometricSetting.apk"
FACE_ASSETS="$APKTOOL_DIR/system/priv-app/BiometricSetting/BiometricSetting.apk/assets"
EVAL "mkdir -p \"$FACE_ASSETS\""
for FACE_TYPE in B0 B1 B2 BX; do
    EVAL "unzip -p \"$FACE_STOCK_APK\" assets/beyond_punch_cut_ani_$FACE_TYPE.json > \"$FACE_ASSETS/punch_hole_ic_${FACE_TYPE,,}.json\"" || return 1
    EVAL "unzip -p \"$FACE_STOCK_APK\" assets/beyond_punch_cut_ani_${FACE_TYPE}_invert.json > \"$FACE_ASSETS/punch_hole_ic_${FACE_TYPE,,}_whitebg.json\"" || return 1
done
unset FACE_LIB FACE_ALLOWLIST FACE_SEPOLICY FACE_STOCK_APK FACE_ASSETS FACE_TYPE
