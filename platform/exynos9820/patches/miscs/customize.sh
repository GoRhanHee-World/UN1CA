LOG "- Disabling encryption"
LINE=$(sed -n "/^\/dev\/block\/by-name\/userdata/=" "$WORK_DIR/vendor/etc/fstab.exynos9820")
sed -i "${LINE}s/,fileencryption=ice//g" "$WORK_DIR/vendor/etc/fstab.exynos9820"

# ODE
sed -i -e "/ODE/d" -e "/keydata/d" -e "/keyrefuge/d" "$WORK_DIR/vendor/etc/fstab.exynos9820"

LOG_STEP_IN "- Enabling updateable APEX images"
SET_PROP "vendor" "ro.apex.updatable" "true"
LOG_STEP_OUT

LOG_STEP_IN "- Enabling IncrementalFS"
SET_PROP "vendor" "ro.incremental.enable" "yes"
LOG_STEP_OUT

LOG_STEP_IN "- Enabling FS Verity"
SET_PROP "vendor" "ro.apk_verity.mode" "2"
LOG_STEP_OUT

LOG_STEP_IN "- Setting /data to F2FS"
FROM="noatime,nosuid,nodev,noauto_da_alloc,discard,journal_checksum,data=ordered,errors=panic"
TO="noatime,nosuid,nodev,discard,usrquota,grpquota,fsync_mode=nobarrier,reserve_root=32768,resgid=5678"
sed -i -e "${LINE}s/ext4/f2fs/g" -e "${LINE}s/$FROM/$TO/g" "$WORK_DIR/vendor/etc/fstab.exynos9820"
LOG_STEP_OUT

LOG_STEP_IN "- Disabling A2DP Offload"
SET_PROP "system" persist.bluetooth.a2dp_offload.disabled "true"
LOG_STEP_OUT

# The GPU can't keep up with it at WQHD+. Only the default, a choice made in UN1CA Settings is kept.
LOG_STEP_IN "- Disabling the live blur effect by default"
SET_PROP "system" "persist.sys.unica.nativeblur" "false"
LOG_STEP_OUT

LOG_STEP_IN "- Bypassing Frp Locks"
SET_PROP "vendor" "ro.frp.pst" ""
SET_PROP "product" "ro.frp.pst" ""
LOG_STEP_OUT

LOG_STEP_IN "- Setting SF flags"
SET_PROP "vendor" "debug.sf.latch_unsignaled" "1"
SET_PROP "vendor" "debug.sf.high_fps_late_app_phase_offset_ns" "0"
SET_PROP "vendor" "debug.sf.high_fps_late_sf_phase_offset_ns" "0"
LOG_STEP_OUT

# Stock boots at WQHD+ and lets the framework switch to FHD+, so ro.sf.lcd_density is the FHD+ one.
# Without resolution switching the panel stays at its native size and needs the native density.
# SurfaceFlinger reads the ro.sf.init one and falls back to 213 when it is unset.
if ! $TARGET_COMMON_SUPPORT_DYN_RESOLUTION_CONTROL; then
    LOG_STEP_IN "- Setting the native display density"
    LCD_DENSITY="$(GET_PROP "vendor" "ro.sf.init.lcd_density")"
    if [ "$LCD_DENSITY" ]; then
        SET_PROP "vendor" "ro.sf.lcd_density" "$LCD_DENSITY"
    else
        LCD_DENSITY="$(GET_PROP "vendor" "ro.sf.lcd_density")"
        [ "$LCD_DENSITY" ] || ABORT "No display density in the vendor props"
        SET_PROP "vendor" "ro.sf.init.lcd_density" "$LCD_DENSITY"
    fi
    LOG_STEP_OUT
    unset LCD_DENSITY
fi

LOG_STEP_IN "- Disabling HFR"
SET_PROP "vendor" "debug.sf.show_refresh_rate_overlay_render_rate" "true"
SET_PROP "vendor" "ro.surface_flinger.game_default_frame_rate_override" "60"
SET_PROP "vendor" "ro.surface_flinger.enable_frame_rate_override" "false"
SET_PROP "vendor" "ro.surface_flinger.use_content_detection_for_refresh_rate" "false"
LOG_STEP_OUT

LOG_STEP_IN "- Enabling Vulkan"
SET_PROP "vendor" "ro.hwui.use_vulkan" "true"
SET_PROP "vendor" "debug.hwui.use_hint_manager" "true"
LOG_STEP_OUT

# For some reason we are missing 2 permissions here: android.hardware.security.model.compatible and android.software.controls
# First one is related to encryption and second one to SmartThings Device Control
LOG "- Patching vendor permissions"
sed -i '$d' "$WORK_DIR/vendor/etc/permissions/handheld_core_hardware.xml"
{
    echo ""
    echo "    <!-- Indicate support for the Android security model per the CDD. -->"
    echo "    <feature name=\"android.hardware.security.model.compatible\"/>"
    echo ""
    echo "    <!--  Feature to specify if the device supports controls.  -->"
    echo "    <feature name=\"android.software.controls\"/>"
    echo "</permissions>"
} >> "$WORK_DIR/vendor/etc/permissions/handheld_core_hardware.xml"

LOG_STEP_IN "- Setting stock Bluetooth profiles" # from M625F 13
SET_PROP "product" "bluetooth.profile.asha.central.enabled" "true"
SET_PROP "product" "bluetooth.profile.a2dp.source.enabled" "true"
SET_PROP "product" "bluetooth.profile.avrcp.target.enabled" "true"
SET_PROP "product" "bluetooth.profile.bap.broadcast.assist.enabled" "false"
SET_PROP "product" "bluetooth.profile.bap.broadcast.source.enabled" "false"
SET_PROP "product" "bluetooth.profile.bap.unicast.client.enabled" "false"
SET_PROP "product" "bluetooth.profile.bas.client.enabled" "false"
SET_PROP "product" "bluetooth.profile.csip.set_coordinator.enabled" "false"
SET_PROP "product" "bluetooth.profile.gatt.enabled" "true"
SET_PROP "product" "bluetooth.profile.hap.client.enabled" "false"
SET_PROP "product" "bluetooth.profile.hfp.ag.enabled" "true"
SET_PROP "product" "bluetooth.profile.hid.device.enabled" "true"
SET_PROP "product" "bluetooth.profile.hid.host.enabled" "true"
SET_PROP "product" "bluetooth.profile.map.server.enabled" "true"
SET_PROP "product" "bluetooth.profile.mcp.server.enabled" "false"
SET_PROP "product" "bluetooth.profile.opp.enabled" "false"
SET_PROP "product" "bluetooth.profile.pan.nap.enabled" "true"
SET_PROP "product" "bluetooth.profile.pan.panu.enabled" "true"
SET_PROP "product" "bluetooth.profile.pbap.server.enabled" "true"
SET_PROP "product" "bluetooth.profile.sap.server.enabled" "true"
SET_PROP "product" "bluetooth.profile.ccp.server.enabled" "false"
SET_PROP "product" "bluetooth.profile.vcp.controller.enabled" "false"

# Devices without a /metadata partition need a writable tmpfs for aconfigd
if [ -f "$WORK_DIR/system/system/etc/init/aconfigd.rc" ] && ! grep -q "mount tmpfs tmpfs /metadata" "$WORK_DIR/system/system/etc/init/aconfigd.rc"; then
    sed -i '/^on early-init$/a\    mount tmpfs tmpfs /metadata nodev noexec nosuid mode=0755,uid=0,gid=1000\n    restorecon /metadata' "$WORK_DIR/system/system/etc/init/aconfigd.rc"
fi

# Android 16 bionic/scudo requires mremap in media seccomp policies
sed -i 's/^mremap: arg3 == 3$/mremap: 1/' "$WORK_DIR/vendor/etc/seccomp_policy/samsung.software.media.c2-base-policy"
grep -q "^mremap:" "$WORK_DIR/vendor/etc/seccomp_policy/mediacodec.policy" || printf "\nmremap: 1\n" >> "$WORK_DIR/vendor/etc/seccomp_policy/mediacodec.policy"

# Exynos 9820/9825 uses Keymaster 4.0 (no IRemotelyProvisionedComponent / RKPD).
# Disable RKP-only mode from One UI 8.5 product/etc/build.prop so keystore2
# falls back to Keymaster 4.0 attestation instead of failing with HARDWARE_TYPE_UNAVAILABLE.
SET_PROP "product" "remote_provisioning.tee.rkp_only" "0"

# Fix ACodec::reconfigEncoder4OtherApps FORTIFY crash (fread 512 into 255-byte buffer)
# These bytes match the S24 One UI 9 source
HEX_PATCH "$WORK_DIR/system/system/lib64/libstagefright.so" \
    "02408052e30314aae41f8052" "c21f8052e30314aae41f8052"

# Android 17 libui.so blocks Gralloc2/3Mapper when android_get_device_api_level() > 35;
# NOP the three b.gt guards so Exynos 9820/9825 gralloc-mapper@2.0-impl-2.1 loads.
LOG "- Patching libui.so to allow Gralloc2Mapper on API 37"
HEX_PATCH "$WORK_DIR/system/system/lib64/libui.so" "1f8c0071ac030054" "1f8c00711f2003d5"
HEX_PATCH "$WORK_DIR/system/system/lib64/libui.so" "1f8c0071ac050054" "1f8c00711f2003d5"
HEX_PATCH "$WORK_DIR/system/system/lib64/libui.so" "1f8c00716c000054" "1f8c00711f2003d5"

# Android 17 SkiaRenderEngine: use skiaglthreaded on Mali-G76 and skip hole-punch shader priming
SET_PROP "system" "debug.renderengine.backend" "skiaglthreaded"
SET_PROP "system" "service.sf.prime_shader_cache" "0"

# Android 17 Surface::disconnect() resets the generation number of the Surface but not the one of its
# buffer queue. MediaCodec sets it right before a reconnect, so ACodec (OMX) can no longer attach its
# buffers when an app moves a playing video to another surface: MediaCodec.setOutputSurface() fails.
# [str wzr, [x19, #0x388]] -> [nop]
LOG "- Patching libgui.so to keep the generation number of a Surface"
HEX_PATCH "$WORK_DIR/system/system/lib64/libgui.so" "7fa212397f8a03b968320e39" "7fa212391f2003d568320e39"
