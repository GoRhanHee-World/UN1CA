# shellcheck disable=SC2034
SKIPUNZIP=1

# The S24 source has no 32-bit libraries, the stock vendor still has 32-bit HALs.
# The runtime must match the source SDK. The S23 FE (r11s) is still on Android 16,
# so use the S23 one; the Exynos only libraries are added by the blobs module.
if [ -e "$WORK_DIR/system/system/lib/libc.so" ] || [ -L "$WORK_DIR/system/system/lib/libc.so" ]; then
    LOG "\033[0;33m! Nothing to do\033[0m"
    return 0
fi

source "$SRC_DIR/scripts/utils/prebuilt_utils.sh" || return 1

if ! grep -q "^ro.build.version.sdk=$SOURCE_PLATFORM_SDK_VERSION$" "$SRC_DIR/prebuilts/samsung/dm1qksx/system/build.prop"; then
    ABORT "The dm1qksx blobs do not match the source SDK ($SOURCE_PLATFORM_SDK_VERSION)"
    return 1
fi

LOG_STEP_IN "- Installing the ARM32 runtime from S23 (dm1qksx)"
ADD_PREBUILT_SYSTEM_TREE "dm1qksx" "lib" || return 1
if [ ! -L "$WORK_DIR/system/system/bin/linker" ]; then
    ADD_TO_WORK_DIR "dm1qksx" "system" "system/bin/linker"
fi
ADD_TO_WORK_DIR "dm1qksx" "system" "system/apex/com.android.runtime.apex"

# In the S24 firmware the ICU libraries are 64-bit only and live in the i18n APEX, while the 32-bit
# libmedia.so of the OMX HAL needs them. Taken from com.android.i18n.apex of S911NKSS8GZL2; the APEX
# itself is not replaced as its jars are part of the preopted boot classpath.
for f in "libandroidicu.so" "libicu.so" "libicui18n.so" "libicuuc.so"; do
    ADD_TO_WORK_DIR "$MODPATH" "system" "system/lib/$f" 0 0 644 "u:object_r:system_lib_file:s0"
done
LOG_STEP_OUT

# Only the vendor HALs are 32-bit, apps stay 64-bit only
LOG_STEP_IN "- Keeping apps 64-bit only"
SET_PROP "vendor" "ro.zygote" "zygote64"
SET_PROP "system" "ro.product.cpu.abilist" "arm64-v8a"
SET_PROP "system" "ro.product.cpu.abilist32" ""
SET_PROP "system" "ro.product.cpu.abilist64" "arm64-v8a"
LOG_STEP_OUT
