SOURCE_FIRMWARE_PATH="$(cut -d "/" -f 1 -s <<< "$SOURCE_FIRMWARE")_$(cut -d "/" -f 2 -s <<< "$SOURCE_FIRMWARE")"

if [[ "$(sha1sum "$WORK_DIR/system/system/apex/com.android.bt.apex" | cut -d " " -f 1)" != \
        "$(sha1sum "$FW_DIR/$SOURCE_FIRMWARE_PATH/system/system/apex/com.android.bt.apex" | cut -d " " -f 1)" ]]; then
    LOG "\033[0;33m! Nothing to do\033[0m"
    unset SOURCE_FIRMWARE_PATH
    return 0
fi

# [
BUILD_APK_IN_APEX()
{
    local INPUT_FILE="$1"
    local OUTPUT_FILE

    if [[ "$INPUT_FILE" == *"javalib"* ]]; then
        OUTPUT_FILE="$WORK_DIR/system/system/framework/$(basename "$INPUT_FILE")"
    else
        OUTPUT_FILE="$WORK_DIR/system/system/${INPUT_FILE/$TMP_DIR\/unknown\/apex_payload\//}"
    fi

    if [ -d "$APKTOOL_DIR/${OUTPUT_FILE//$WORK_DIR\/system\//}" ]; then
        LOG "- Building ${INPUT_FILE//$TMP_DIR\/unknown\//}"
        "$SRC_DIR/scripts/apktool.sh" b "system" "${OUTPUT_FILE//$WORK_DIR\/system\//}" > /dev/null
        if [[ "$OUTPUT_FILE" == *".jar" ]]; then
            LOG "- Zipaligning ${INPUT_FILE//$TMP_DIR\/unknown\//}"
        else
            LOG "- Signing ${INPUT_FILE//$TMP_DIR\/unknown\//}"
        fi

        mv -f "$OUTPUT_FILE" "$INPUT_FILE"

        if [[ "$OUTPUT_FILE" == *".apk" ]]; then
            rm -rf "$(dirname "${APKTOOL_DIR:?}/${OUTPUT_FILE//$WORK_DIR\/system\//}")" "$(dirname "$OUTPUT_FILE")"
        else
            rm -rf "${APKTOOL_DIR:?}/${OUTPUT_FILE//$WORK_DIR\/system\//}" "$OUTPUT_FILE"
        fi
    fi
}

BUILD_APEX()
{
    LOG "- Building ${1//$WORK_DIR/}"

    mkdir -p "$TMP_DIR/build/apk"
    cp -a "$TMP_DIR/original/META-INF" "$TMP_DIR/build/apk/META-INF"

    EVAL "apktool b -j \"$(nproc)\" \"$TMP_DIR\""

    mv -f "$TMP_DIR/dist/$(basename "$1")" "$1"
}

BUILD_PAYLOAD()
{
    LOG "- Building apex_payload.img"

    "$SRC_DIR/scripts/build_fs_image.sh" "ext4" --no-avb \
        -o "$TMP_DIR/unknown/apex_payload.img" -p "system" \
        "$TMP_DIR/unknown/apex_payload" "$TMP_DIR/unknown/file_context-apex_payload" "$TMP_DIR/unknown/fs_config-apex_payload" \
        > /dev/null
    rm -rf "$TMP_DIR/unknown/apex_payload" "$TMP_DIR/unknown/file_context-apex_payload" "$TMP_DIR/unknown/fs_config-apex_payload"
}

DECODE_APEX()
{
    LOG "- Decoding ${1//$WORK_DIR/}"
    EVAL "apktool d -j \"$(nproc)\" -o \"$TMP_DIR\" -r \"$1\""
}

DECODE_APK_IN_APEX()
{
    local INPUT_FILE="$1"
    local OUTPUT_FILE

    if [[ "$INPUT_FILE" == *"javalib"* ]]; then
        OUTPUT_FILE="$WORK_DIR/system/system/framework/$(basename "$INPUT_FILE")"
    else
        mkdir -p "$WORK_DIR/system/system/$(dirname "${INPUT_FILE/$TMP_DIR\/unknown\/apex_payload\//}")"
        OUTPUT_FILE="$WORK_DIR/system/system/${INPUT_FILE/$TMP_DIR\/unknown\/apex_payload\//}"
    fi

    if [ ! -f "$OUTPUT_FILE" ]; then
        mv -f "$INPUT_FILE" "$OUTPUT_FILE"
        LOG "- Decoding ${INPUT_FILE//$TMP_DIR\/unknown\//}"
        DECODE_APK "system" "${OUTPUT_FILE//$WORK_DIR\/system\//}" > /dev/null
    fi
}

EXTRACT_PAYLOAD()
{
    LOG_STEP_IN "- Unpacking apex_payload.img"

    if ! sudo -n -v &> /dev/null; then
        LOG "\033[0;33m! Asking user for sudo password\033[0m"
        if ! sudo -v 2> /dev/null; then
            ABORT "Root permissions are required to unpack APEX image"
        fi
    fi

    LOG_STEP_OUT

    mkdir -p "$TMP_DIR/unknown/apex_payload"
    mkdir -p "$TMP_DIR/tmp_out"
    EVAL "sudo mount -o ro \"$TMP_DIR/unknown/apex_payload.img\" \"$TMP_DIR/tmp_out\""
    EVAL "sudo cp -a -T \"$TMP_DIR/tmp_out\" \"$TMP_DIR/unknown/apex_payload\""
    sudo chown -hR "$(whoami):$(whoami)" "$TMP_DIR/unknown/apex_payload"
    if [ -d "$TMP_DIR/unknown/apex_payload/lost+found" ]; then
        rm -rf "$TMP_DIR/unknown/apex_payload/lost+found"
    fi

    LOG "- Generating fs_config/file_context for apex_payload.img"

    EVAL "sudo find \"$TMP_DIR/tmp_out\" | sudo xargs -I \"{}\" -P \"$(nproc)\" stat -c \"%n %u %g %a capabilities=0x0\" \"{}\" > \"$TMP_DIR/unknown/fs_config-apex_payload\""
    EVAL "sudo find \"$TMP_DIR/tmp_out\" | sudo xargs -I \"{}\" -P \"$(nproc)\" sh -c 'echo \"\$1 \$(getfattr -n security.selinux --only-values -h --absolute-names \"\$1\")\"' \"sh\" \"{}\" > \"$TMP_DIR/unknown/file_context-apex_payload\""
    sort -o "$TMP_DIR/unknown/file_context-apex_payload" "$TMP_DIR/unknown/file_context-apex_payload"
    sort -o "$TMP_DIR/unknown/fs_config-apex_payload" "$TMP_DIR/unknown/fs_config-apex_payload"
    sed -i -e "s|$TMP_DIR/tmp_out |/ |g" -e "s|$TMP_DIR/tmp_out||g" "$TMP_DIR/unknown/file_context-apex_payload"
    sed -i -e "s|\.|\\\.|g" -e "s|\+|\\\+|g" -e "s|\[|\\\[|g" \
        -e "s|\]|\\\]|g" -e "s|\*|\\\*|g" "$TMP_DIR/unknown/file_context-apex_payload"
    sed -i -e "s|$TMP_DIR/tmp_out | |g" -e "s|$TMP_DIR/tmp_out/||g" "$TMP_DIR/unknown/fs_config-apex_payload"

    EVAL "sudo umount \"$TMP_DIR/tmp_out\""
    rm -rf "$TMP_DIR/tmp_out" "$TMP_DIR/unknown/apex_payload.img"
}

LOG_MISSING_PATCHES()
{
    local MESSAGE="Missing SPF patches for condition ($1: [${!1}], $2: [${!2}])"

    if $DEBUG; then
        LOGW "$MESSAGE"
    else
        ABORT "${MESSAGE}. Aborting"
    fi
}

SIGN_APEX()
{
    LOG "- Signing ${1//$WORK_DIR/}"

    local CERT_PREFIX="aosp"
    if $ROM_IS_OFFICIAL; then
        CERT_PREFIX="unica"
    fi

    # https://android.googlesource.com/platform/build/+/refs/tags/android-16.0.0_r4/tools/releasetools/apex_utils.py#394
    EVAL "signapk -a 4096 --align-file-size \"$SRC_DIR/security/${CERT_PREFIX}_platform.x509.pem\" \"$SRC_DIR/security/${CERT_PREFIX}_platform.pk8\" \"$1\" \"$1.signed\""
    mv -f "$1.signed" "$1"
}

SIGN_PAYLOAD()
{
    LOG "- Signing apex_payload.img with AVB"

    local SALT
    # https://android.googlesource.com/platform/system/apex/+/refs/tags/android-16.0.0_r4/apexer/apexer.py#689
    SALT="$(sha256sum "$TMP_DIR/unknown/apex_manifest.pb" | cut -d " " -f 1)"

    # https://android.googlesource.com/platform/system/apex/+/refs/tags/android-16.0.0_r4/apexer/apexer.py#682
    EVAL "avbtool add_hashtree_footer --do_not_generate_fec --algorithm \"SHA256_RSA4096\" --hash_algorithm \"sha256\" --key \"$SRC_DIR/security/avb/testkey_rsa4096.pem\" --prop \"apex.key:com.android.bt\" --salt \"$SALT\" --image \"$TMP_DIR/unknown/apex_payload.img\""
    # https://android.googlesource.com/platform/build/+/refs/tags/android-16.0.0_r4/tools/releasetools/common.py#3775
    EVAL "avbtool extract_public_key --key \"$SRC_DIR/security/avb/testkey_rsa4096.pem\" --output \"$TMP_DIR/unknown/apex_pubkey\""
}
# ]

if [ -d "$TMP_DIR" ]; then
    rm -rf "$TMP_DIR"
fi

DECODE_APEX "$WORK_DIR/system/system/apex/com.android.bt.apex"
EXTRACT_PAYLOAD
BLUETOOTH_APK="$(find "$TMP_DIR/unknown/apex_payload/app" -type f -name Bluetooth.apk -print -quit)"
BLUETOOTH_APP_DIR="$(basename "$(dirname "$BLUETOOTH_APK")")"

# XqFeng: OneUI 9 的 Bluetooth.apk 清单把蓝牙 OPP（分享面板里的“蓝牙”）整条链路都关了：
#   - com.android.bluetooth.opp.* 下的 provider / receiver / 全部 activity 都是 android:enabled="false"；
#   - BluetoothOppService 连 <service> 节点都没有（类仍在 dex 里）。
# 结果：分享面板能出现“蓝牙”，设备选择器也能选，但选完就没了后续——
#   DevicePickerFragment 把结果投给被禁用的 BluetoothOppReceiver，
#   加上服务不存在（am startservice 报 not found），传输链路整条断掉。
# 这里在 APEX 重建前把 OPP 组件全部打开、补回服务声明，并去掉接收器上三星加的
# com.sec.android.settings.permission.SOFT_RESET 发送方限制（AOSP 原生没有这个权限）。
DECODE_APK_IN_APEX "$TMP_DIR/unknown/apex_payload/app/$BLUETOOTH_APP_DIR/Bluetooth.apk"
BT_MANIFEST="$APKTOOL_DIR/system/app/$BLUETOOTH_APP_DIR/Bluetooth.apk/AndroidManifest.xml"
if [ -f "$BT_MANIFEST" ]; then
    python3 - "$BT_MANIFEST" "$APKTOOL_DIR/system/app/$BLUETOOTH_APP_DIR/Bluetooth.apk/smali" <<'PYBT'
import os
import re
import sys

path = sys.argv[1]
text = open(path, encoding="utf-8").read()
changes = []

# 1) 所有 com.android.bluetooth.opp.* 组件置为 enabled
comp_re = re.compile(
    r"<(activity|activity-alias|receiver|provider|service)\s[^>]*?"
    r'android:name="(com\.android\.bluetooth\.opp\.[^"]+)"[^>]*?>',
    re.S)


def enable(m):
    tag = m.group(0)
    name = m.group(2).split(".")[-1]
    if 'android:enabled="false"' in tag:
        changes.append(name + "=on")
        return tag.replace('android:enabled="false"', 'android:enabled="true"')
    if "android:enabled" not in tag:
        changes.append(name + "=on(new)")
        return tag.replace("<" + m.group(1), "<" + m.group(1) + ' android:enabled="true"', 1)
    return tag


text = comp_re.sub(enable, text)

# 2) 去掉 OPP 接收器上三星加的发送方权限（AOSP 原生无此限制，保留会让选择器投递失败）
perm = ' android:permission="com.sec.android.settings.permission.SOFT_RESET"'
if perm in text:
    text = text.replace(perm, "")
    changes.append("receiver-perm-removed")

# 3) 不再补 <service> 节点
# OneUI 9 把 BluetoothOppService 重构成 BluetoothOppService(AdapterService)，
# 只能由 AdapterService 直接 new 出来。清单声明会导致 Class.newInstance 抛
# InstantiationException: has no zero argument constructor，整条蓝牙进程崩溃
# （分享面板选完设备“一闪而过”就是这么来的）。
# 开关改为 __props 补丁里的 sysprop bluetooth.profile.opp.enabled=true。
changes.append("service=skip(ctor-arg)")

open(path, "w", encoding="utf-8").write(text)
print("- Bluetooth OPP: " + ", ".join(changes))

# 4) 强制 OPP 走 RFCOMM（AOSP 标准通道）
# OneUI 9 在 SDP 返回 GoepL2capPsm 且 Knox 授权时会走 OBEX over L2CAP。
# 实测（华为对端，PSM 4131）：L2CAP connect 154ms / 62ms 均成功，之后 50 秒零回包，
# 最终 MSG_CONNECT_TIMEOUT -> Response error code 144，分享记录停在 0 字节。
# 跨厂商对端在该 PSM 上不应答 OBEX CONNECT，而 RFCOMM 是 OPP 的通用通道，
# 因此在 SocketConnectThread.run() 的分发点直接跳 RFCOMM 分支。
smali_root = sys.argv[2] if len(sys.argv) > 2 else ""
smali = os.path.join(smali_root,
                     "com", "android", "bluetooth", "opp",
                     "BluetoothOppTransfer$SocketConnectThread.smali")
head = ('    iget-boolean v5, p0, Lcom/android/bluetooth/opp/BluetoothOppTransfer'
        '$SocketConnectThread;->mSdpInitiated:Z\n\n')
if os.path.isfile(smali):
    code = open(smali, encoding="utf-8").read()
    if head + "    goto/16 :cond_6\n" in code:
        print("- Bluetooth OPP: 强制 RFCOMM 已存在")
    elif head + "    if-eqz v5, :cond_6\n" in code:
        code = code.replace(head + "    if-eqz v5, :cond_6\n",
                            head + "    goto/16 :cond_6\n", 1)
        open(smali, "w", encoding="utf-8").write(code)
        print("- Bluetooth OPP: 强制 RFCOMM（跳过 OBEX over L2CAP）")
    else:
        print("- Bluetooth OPP: ! 未找到 L2CAP 分发点，RFCOMM 补丁未应用")
else:
    print("- Bluetooth OPP: ! smali 目录不存在: " + smali)
PYBT
else
    LOGW "! Bluetooth OPP: 解码后的 AndroidManifest.xml 不存在，跳过"
fi

# SEC_PRODUCT_FEATURE_BLUETOOTH_SUPPORT_A2DPSINK_PROFILE
A2DP_SINK_PATCH="0001-Disable-SUPPORT_A2DPSINK_PROFILE-support.patch"
if [ "$SOURCE_PLATFORM_SDK_VERSION" -ge 37 ]; then
    A2DP_SINK_PATCH="0002-Disable-SUPPORT_A2DPSINK_PROFILE-oneui9.patch"
fi
if $SOURCE_BLUETOOTH_SUPPORT_A2DPSINK_PROFILE; then
    if ! $TARGET_BLUETOOTH_SUPPORT_A2DPSINK_PROFILE; then
        DECODE_APK_IN_APEX "$TMP_DIR/unknown/apex_payload/app/$BLUETOOTH_APP_DIR/Bluetooth.apk"
        LOG "- Applying \"Disable SUPPORT_A2DPSINK_PROFILE support\" to apex_payload/app/$BLUETOOTH_APP_DIR/Bluetooth.apk"
        APPLY_PATCH "system" "system/app/$BLUETOOTH_APP_DIR/Bluetooth.apk" \
            "$MODPATH/a2dp_sink/Bluetooth.apk/$A2DP_SINK_PATCH" \
            > /dev/null
        DECODE_APK_IN_APEX "$TMP_DIR/unknown/apex_payload/javalib/framework-bluetooth.jar"
        LOG "- Applying \"Disable SUPPORT_A2DPSINK_PROFILE support\" to apex_payload/javalib/framework-bluetooth.jar"
        APPLY_PATCH "system" "system/framework/framework-bluetooth.jar" \
            "$MODPATH/a2dp_sink/framework-bluetooth.jar/0001-Disable-SUPPORT_A2DPSINK_PROFILE-support.patch" \
            > /dev/null
    fi
else
    if $TARGET_BLUETOOTH_SUPPORT_A2DPSINK_PROFILE; then
        # TODO handle this condition
        LOG_MISSING_PATCHES "SOURCE_BLUETOOTH_SUPPORT_A2DPSINK_PROFILE" "TARGET_BLUETOOTH_SUPPORT_A2DPSINK_PROFILE"
    fi
fi

# SEC_PRODUCT_FEATURE_BLUETOOTH_SUPPORT_A2DP_SBM
if ! $SOURCE_BLUETOOTH_SUPPORT_A2DP_SBM; then
    if $TARGET_BLUETOOTH_SUPPORT_A2DP_SBM; then
        DECODE_APK_IN_APEX "$TMP_DIR/unknown/apex_payload/app/$BLUETOOTH_APP_DIR/Bluetooth.apk"
        LOG "- Applying \"Enable SUPPORT_A2DP_SBM support\" to apex_payload/app/$BLUETOOTH_APP_DIR/Bluetooth.apk"
        APPLY_PATCH "system" "system/app/$BLUETOOTH_APP_DIR/Bluetooth.apk" \
            "$MODPATH/sbm/Bluetooth.apk/0001-Enable-SUPPORT_A2DP_SBM-support.patch" \
            > /dev/null
    fi
else
    if ! $TARGET_BLUETOOTH_SUPPORT_A2DP_SBM; then
        # TODO handle this condition
        LOG_MISSING_PATCHES "SOURCE_BLUETOOTH_SUPPORT_A2DP_SBM" "TARGET_BLUETOOTH_SUPPORT_A2DP_SBM"
    fi
fi

# SEC_PRODUCT_FEATURE_BLUETOOTH_SUPPORT_HEAD_SAR_BACKOFF
if ! $SOURCE_BLUETOOTH_SUPPORT_HEAD_SAR_BACKOFF; then
    if $TARGET_BLUETOOTH_SUPPORT_HEAD_SAR_BACKOFF; then
        DECODE_APK_IN_APEX "$TMP_DIR/unknown/apex_payload/app/$BLUETOOTH_APP_DIR/Bluetooth.apk"
        LOG "- Applying \"Enable SUPPORT_HEAD_SAR_BACKOFF support\" to apex_payload/app/$BLUETOOTH_APP_DIR/Bluetooth.apk"
        APPLY_PATCH "system" "system/app/$BLUETOOTH_APP_DIR/Bluetooth.apk" \
            "$MODPATH/head_sar/Bluetooth.apk/0001-Enable-SUPPORT_HEAD_SAR_BACKOFF-support.patch" \
            > /dev/null
    fi
else
    if ! $TARGET_BLUETOOTH_SUPPORT_HEAD_SAR_BACKOFF; then
        # TODO handle this condition
        LOG_MISSING_PATCHES "SOURCE_BLUETOOTH_SUPPORT_HEAD_SAR_BACKOFF" "TARGET_BLUETOOTH_SUPPORT_HEAD_SAR_BACKOFF"
    fi
fi

# SEC_PRODUCT_FEATURE_BLUETOOTH_SUPPORT_XLNA_CONTROL
if $SOURCE_BLUETOOTH_SUPPORT_XLNA_CONTROL; then
    if ! $TARGET_BLUETOOTH_SUPPORT_XLNA_CONTROL; then
        DECODE_APK_IN_APEX "$TMP_DIR/unknown/apex_payload/app/$BLUETOOTH_APP_DIR/Bluetooth.apk"
        LOG "- Applying \"Disable SUPPORT_XLNA_CONTROL support\" to apex_payload/app/$BLUETOOTH_APP_DIR/Bluetooth.apk"
        APPLY_PATCH "system" "system/app/$BLUETOOTH_APP_DIR/Bluetooth.apk" \
            "$MODPATH/xlna/Bluetooth.apk/0001-Disable-SUPPORT_XLNA_CONTROL-support.patch" \
            > /dev/null
    fi
else
    if $TARGET_BLUETOOTH_SUPPORT_XLNA_CONTROL; then
        DECODE_APK_IN_APEX "$TMP_DIR/unknown/apex_payload/app/$BLUETOOTH_APP_DIR/Bluetooth.apk"
        LOG "- Applying \"Enable SUPPORT_XLNA_CONTROL support\" to apex_payload/app/$BLUETOOTH_APP_DIR/Bluetooth.apk"
        APPLY_PATCH "system" "system/app/$BLUETOOTH_APP_DIR/Bluetooth.apk" \
            "$MODPATH/xlna/Bluetooth.apk/0001-Enable-SUPPORT_XLNA_CONTROL-support.patch" \
            > /dev/null
    fi
fi

# Disable VaultKeeper support
# Before: [tbnz w8, #0, #0xXXXXXX]
# After: [b #0xXXXXXX]
if [ "$SOURCE_PLATFORM_SDK_VERSION" -ge "37" ]; then
    # S928NKSS6EZL2: ldrb w8, [x20, #0x4b5]; tbnz w8, #0, +0xa8.
    HEX_PATCH "$TMP_DIR/unknown/apex_payload/lib64/libbluetooth_jni.so" \
        "88d6523948050037" "88d652392a000014" > /dev/null
else
LOG "- Patching \"28f7773948050037\" to \"28f777392a000014\" in apex_payload/lib64/libbluetooth_jni.so"
HEX_PATCH "$TMP_DIR/unknown/apex_payload/lib64/libbluetooth_jni.so" \
    "28f7773948050037" "28f777392a000014" > /dev/null

fi

BUILD_APK_IN_APEX "$TMP_DIR/unknown/apex_payload/app/$BLUETOOTH_APP_DIR/Bluetooth.apk"
BUILD_APK_IN_APEX "$TMP_DIR/unknown/apex_payload/javalib/framework-bluetooth.jar"
BUILD_PAYLOAD
SIGN_PAYLOAD
BUILD_APEX "$WORK_DIR/system/system/apex/com.android.bt.apex"
SIGN_APEX "$WORK_DIR/system/system/apex/com.android.bt.apex"

rm -rf "$TMP_DIR"

unset SOURCE_FIRMWARE_PATH BLUETOOTH_APK BLUETOOTH_APP_DIR A2DP_SINK_PATCH
unset -f BUILD_APK_IN_APEX BUILD_APEX BUILD_PAYLOAD \
    DECODE_APEX DECODE_APK_IN_APEX EXTRACT_PAYLOAD \
    LOG_MISSING_PATCHES SIGN_APEX SIGN_PAYLOAD
