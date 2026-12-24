KERNEL_REPO="https://github.com/GoRhanHee-World/android_kernel_samsung_exynos9820"
KERNEL_TAG="$TARGET_CODENAME-20261224"
KERNEL_ZIP="ExtremeKRNL-Nexus-v1-GoRhanHee-ksu-20261224-bdb4e086-$TARGET_CODENAME.zip"

LOG_STEP_IN "- Adding ExtremeKRNL ($KERNEL_TAG)"

if [ -d "$TMP_DIR" ]; then
    EVAL "rm -rf \"$TMP_DIR\""
fi
EVAL "mkdir -p \"$TMP_DIR\" \"$WORK_DIR/kernel\""

DOWNLOAD_FILE "$KERNEL_REPO/releases/download/$KERNEL_TAG/$KERNEL_ZIP" "$TMP_DIR/kernel.zip" || return 1

# The dtb partition image is called dt.img in Samsung firmwares and in our scripts
for f in "boot.img:boot.img" "dtb.img:dt.img" "dtbo.img:dtbo.img"; do
    LOG "- Replacing ${f#*:}"
    EVAL "unzip -p \"$TMP_DIR/kernel.zip\" \"files/${f%:*}\" > \"$TMP_DIR/${f#*:}\"" || return 1
    if [ ! -s "$TMP_DIR/${f#*:}" ]; then
        ABORT "Missing or empty kernel image: ${f%:*}"
    fi
    EVAL "mv -f \"$TMP_DIR/${f#*:}\" \"$WORK_DIR/kernel/${f#*:}\"" || return 1
done

if [ "$(wc -c < "$WORK_DIR/kernel/boot.img")" -gt "$TARGET_BOOT_PARTITION_SIZE" ]; then
    ABORT "boot.img exceeds the target boot partition size"
fi
if [ "$(wc -c < "$WORK_DIR/kernel/dtbo.img")" -gt "$TARGET_DTBO_PARTITION_SIZE" ]; then
    ABORT "dtbo.img exceeds the target DTBO partition size"
fi

EVAL "rm -rf \"$TMP_DIR\""

unset KERNEL_REPO KERNEL_TAG KERNEL_ZIP
LOG_STEP_OUT
