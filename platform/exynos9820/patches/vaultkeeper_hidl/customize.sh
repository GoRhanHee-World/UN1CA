# shellcheck disable=SC2034
SKIPUNZIP=1

# From SM-S711B (S711BXXSHGZG1). The native methods are the same as in the One UI 9 libvkjni.so.
LOG_STEP_IN "- Replacing the AIDL VaultKeeper libraries with the HIDL ones"
for f in "libvkjni.so" "libvkmanager.so" "vendor.samsung.hardware.security.vaultkeeper@2.0.so"; do
    ADD_TO_WORK_DIR "$MODPATH" "system" "system/lib64/$f" 0 0 644 "u:object_r:system_lib_file:s0"
done
LOG_STEP_OUT
