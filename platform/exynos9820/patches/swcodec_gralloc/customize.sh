# shellcheck disable=SC2034
SKIPUNZIP=1

# [
ADD_SWCODEC_LIBUI()
{
    local APEX
    local DIR="$1"
    local LIB="$DIR/system/lib64/libui.swcodec.so"

    APEX="$(find "$WORK_DIR/system/system/apex" -maxdepth 1 -type f -name "com.google.android.media.swcodec*.apex" -print -quit)"
    if [ ! "$APEX" ]; then
        ABORT "Missing the swcodec APEX"
        return 1
    fi

    mkdir -p "$DIR/system/lib64"

    if unzip -l "$APEX" original_apex > /dev/null 2>&1; then
        unzip -p "$APEX" original_apex > "$DIR/swcodec.apex" || return 1
        APEX="$DIR/swcodec.apex"
    fi
    unzip -p "$APEX" apex_payload.img > "$DIR/payload.img" || return 1

    if [ "$(READ_BYTES_AT "$DIR/payload.img" 1024 4)" = "e0f5e1e2" ]; then
        EVAL "fsck.erofs --extract=\"$DIR/payload\" --no-preserve \"$DIR/payload.img\"" || return 1
        cp -f "$DIR/payload/lib64/libui.so" "$LIB" || return 1
    else
        debugfs -R "dump /lib64/libui.so $LIB" "$DIR/payload.img" > /dev/null 2>&1
    fi
    if [ ! -s "$LIB" ]; then
        ABORT "Missing libui.so in the swcodec APEX"
        return 1
    fi

    # Same three guards as in /system/lib64/libui.so (see miscs)
    HEX_PATCH "$LIB" "1f8c0071ac030054" "1f8c00711f2003d5" || return 1
    HEX_PATCH "$LIB" "1f8c0071ac050054" "1f8c00711f2003d5" || return 1
    HEX_PATCH "$LIB" "1f8c00716c000054" "1f8c00711f2003d5" || return 1

    ADD_TO_WORK_DIR "$DIR" "system" "system/lib64/libui.swcodec.so" 0 0 644 "u:object_r:system_lib_file:s0"
}
# ]

if [ "$SOURCE_PLATFORM_SDK_VERSION" -ge 37 ]; then
    LOG_STEP_IN "- Allowing Gralloc2Mapper in the software video codecs"

    SWCODEC_TMP_DIR="$(mktemp -d)" || return 1
    if ! ADD_SWCODEC_LIBUI "$SWCODEC_TMP_DIR"; then
        rm -rf "$SWCODEC_TMP_DIR"
        return 1
    fi
    rm -rf "$SWCODEC_TMP_DIR"

    ADD_TO_WORK_DIR "$MODPATH/files" "system" "system/etc/init/unica.swcodec-libui.rc" \
        0 0 644 "u:object_r:system_file:s0"

    if $TARGET_OS_BUILD_SYSTEM_EXT_PARTITION; then
        SWCODEC_SEPOLICY="$WORK_DIR/system_ext/etc/selinux/system_ext_sepolicy.cil"
    else
        SWCODEC_SEPOLICY="$WORK_DIR/system/system/system_ext/etc/selinux/system_ext_sepolicy.cil"
    fi
    if ! grep -q '^;; UN1CA swcodec libui' "$SWCODEC_SEPOLICY"; then
        EVAL "cat \"$MODPATH/files/swcodec_libui.cil\" >> \"$SWCODEC_SEPOLICY\""
    fi

    unset SWCODEC_TMP_DIR SWCODEC_SEPOLICY
    LOG_STEP_OUT
fi

unset -f ADD_SWCODEC_LIBUI
