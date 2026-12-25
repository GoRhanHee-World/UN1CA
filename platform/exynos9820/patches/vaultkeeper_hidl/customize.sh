# shellcheck disable=SC2034
SKIPUNZIP=1

# From SM-S711B (S711BXXSHGZG1). The native methods are the same as in the One UI 9 libvkjni.so.
LOG_STEP_IN "- Adding the HIDL VaultKeeper libraries"
for f in "libvkjni.so" "libvkmanhidl.so" "vendor.samsung.hardware.security.vaultkeeper@2.0.so"; do
    ADD_TO_WORK_DIR "$MODPATH" "system" "system/lib64/$f" 0 0 644 "u:object_r:system_lib_file:s0"
done

# The Bluetooth APEX links to /system/lib64/libvkmanager.so and cannot load HIDL libraries, so that one
# has to stay. VaultKeeperService gets the HIDL one under its own name: libvkmanager.so -> libvkmanhidl.so
for f in "libvkjni.so" "libvkmanhidl.so"; do
    HEX_PATCH "$WORK_DIR/system/system/lib64/$f" \
        "6c6962766b6d616e616765722e736f" "6c6962766b6d616e6869646c2e736f"
done
LOG_STEP_OUT

# The vault list of the S10 is older than One UI 9: DMC (DmcService), SWIFI (Secure Wi-Fi) and RAMPART
# (Auto Blocker) are refused with -18 each time, and vaultkeeperd collects a log for it.
if [ "$SOURCE_PLATFORM_SDK_VERSION" -ge 37 ]; then
    APPLY_PATCH "system" "system/framework/services.jar" \
        "$MODPATH/0001-Refuse-the-vaults-the-S10-does-not-have.patch" || return 1
fi
