#!/usr/bin/env bash
# Copyright (c) 2026 GoRhanHee
# SPDX-License-Identifier: GPL-3.0-or-later

# Runs after the APKs/JARs are built (scripts/make_rom.sh).
#
# The boot image has to be compiled on the device, and odrefresh only compiles what the boot image profile lists.
# The stock profile does not match our patched framework.jar (and is removed with the other dexpreopt files),
# which leaves the whole UI toolkit interpreted. Create one for the framework.jar of this very build instead.

# [
source "$SRC_DIR/scripts/utils/module_utils.sh" || exit 1

# https://android.googlesource.com/platform/prebuilts/module_sdk/art/+/refs/heads/android17-release
PROFMAN_URL="https://android.googlesource.com/platform/prebuilts/module_sdk/art/+/28d24261d3f7d9b43e71feb9ecbfdbc2a4261457/current/host-exports/x86_64/bin/profman?format=TEXT"
PROFMAN_SHA256="351bd9af4eb92c535cb90f04ca8a269bafd32de956a1461d91665b7493b601d2"

FRAMEWORK_JAR="$WORK_DIR/system/system/framework/framework.jar"
FRAMEWORK_SMALI="$APKTOOL_DIR/system/framework/framework.jar"
BOOT_PROFILE="$WORK_DIR/system/system/etc/boot-image.prof"
SPRITE_APK="system/priv-app/SpriteWallpaper/SpriteWallpaper.apk"
WALLPAPER_APK="system/priv-app/wallpaper-res/wallpaper-res.apk"

# Code used to draw, animate and handle the input of every app
CLASSES="android/(view|widget|animation|graphics|os|text|util|content|app|window|transition|hardware/display|database|net/Uri|provider|media/Audio)"
CLASSES+="|com/android/internal/(os|policy|util|graphics|view|widget|jank|protolog)"
CLASSES+="|com/samsung/android/(view|widget|animation|rune)"
# ]

# The stock list names mfhdr/llhdr mpi v1, which the One UI 9 camera app does not know: HDR shots closed the
# camera. Use the ArcSoft v1 nodes, patches/camera adds their libraries.
LOG_STEP_IN true "Adjusting the camera HDR nodes"
CAMERA_LIB_INFO="$(GET_FLOATING_FEATURE_CONFIG "SEC_FLOATING_FEATURE_CAMERA_CONFIG_VENDOR_LIB_INFO")"
CAMERA_LIB_INFO="${CAMERA_LIB_INFO//mfhdr.mpi.v1/mfhdr.arcsoft.v1}"
CAMERA_LIB_INFO="${CAMERA_LIB_INFO//llhdr.mpi.v1/llhdr.arcsoft.v1}"
if [[ "$CAMERA_LIB_INFO" != *"mfhdr.arcsoft.v1"* ]] || [[ "$CAMERA_LIB_INFO" != *"llhdr.arcsoft.v1"* ]]; then
    LOGE "Unknown camera HDR nodes: $CAMERA_LIB_INFO"
    exit 1
fi
SET_FLOATING_FEATURE_CONFIG "SEC_FLOATING_FEATURE_CAMERA_CONFIG_VENDOR_LIB_INFO" "$CAMERA_LIB_INFO" || exit 1
unset CAMERA_LIB_INFO
LOG_STEP_OUT

if [ -d "$APKTOOL_DIR/$WALLPAPER_APK" ]; then
    LOG_STEP_IN true "Adjusting the default wallpapers"
    for APK in "$SPRITE_APK" "$WALLPAPER_APK"; do
        for PATCH in "$SRC_DIR/platform/$TARGET_PLATFORM/wallpaper/${APK##*/}/"*.patch; do
            APPLY_PATCH "system" "$APK" "$PATCH" || exit 1
        done
        "$SRC_DIR/scripts/apktool.sh" b -j 2 "system" "$APK" || exit 1
    done
    unset APK PATCH
    LOG_STEP_OUT
else
    LOGW "The wallpapers have not been replaced (debug build), nothing to adjust"
fi

LOG_STEP_IN true "Creating the boot image profile"

if [ ! -d "$FRAMEWORK_SMALI" ]; then
    LOGE "Folder not found: ${FRAMEWORK_SMALI//$SRC_DIR\//}"
    exit 1
fi

[ -d "$TMP_DIR" ] && EVAL "rm -rf \"$TMP_DIR\""
mkdir -p "$TMP_DIR"

LOG "- Downloading profman"
DOWNLOAD_FILE "$PROFMAN_URL" "$TMP_DIR/profman.txt" || exit 1
base64 -d "$TMP_DIR/profman.txt" > "$TMP_DIR/profman" 2> /dev/null
if [[ "$(sha256sum "$TMP_DIR/profman" | cut -d " " -f 1)" != "$PROFMAN_SHA256" ]]; then
    LOGE "profman checksum does not match"
    exit 1
fi
chmod +x "$TMP_DIR/profman"

LOG "- Listing the framework classes"
find "$FRAMEWORK_SMALI" -type f -path "$FRAMEWORK_SMALI/smali*" -name "*.smali" -printf "%P\n" \
    | cut -d "/" -f 2- | grep -E "^($CLASSES)" | LC_ALL=C sort -u \
    | sed -e "s/^/HSPL/" -e "s/\.smali$/;->*/" > "$TMP_DIR/rules.txt"
if [ "$(wc -l < "$TMP_DIR/rules.txt")" -lt "10000" ]; then
    LOGE "Not enough framework classes found: $(wc -l < "$TMP_DIR/rules.txt")"
    exit 1
fi

LOG "- Creating /system/etc/boot-image.prof"
rm -f "$BOOT_PROFILE"
EVAL "\"$TMP_DIR/profman\" --create-profile-from=\"$TMP_DIR/rules.txt\" --apk=\"$FRAMEWORK_JAR\" --dex-location=/system/framework/framework.jar --reference-profile-file=\"$BOOT_PROFILE\" --output-profile-type=boot" || exit 1
if [ ! -f "$BOOT_PROFILE" ] || [ "$(wc -c < "$BOOT_PROFILE")" -lt "10000" ]; then
    LOGE "The boot image profile is empty"
    exit 1
fi
SET_METADATA "system" "system/etc/boot-image.prof" 0 0 644 "u:object_r:system_file:s0" || exit 1

EVAL "rm -rf \"$TMP_DIR\""

LOG_STEP_OUT

exit 0
