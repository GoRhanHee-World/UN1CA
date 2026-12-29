#!/usr/bin/env bash
# Copyright (c) 2026 GoRhanHee
# SPDX-License-Identifier: GPL-3.0-or-later

# Runs after the APKs/JARs are built (scripts/make_rom.sh).

# [
source "$SRC_DIR/scripts/utils/module_utils.sh" || exit 1

SPRITE_APK="system/priv-app/SpriteWallpaper/SpriteWallpaper.apk"
WALLPAPER_APK="system/priv-app/wallpaper-res/wallpaper-res.apk"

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

"$SRC_DIR/scripts/internal/create_boot_profile.sh" || exit 1

exit 0
