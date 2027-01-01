# vold cannot create the PASS keys when /data is not encrypted, so moving photos to the private album fails.
# The framework patch and the folder only take over in that case. The files are then protected by their owner
# and SELinux label, not by a key. Devices with encryption keep the stock PASS, where vold makes the folder.
# shellcheck disable=SC2034
SKIPUNZIP=1

# The patches are for One UI 9 (smali-37)
[ "$SOURCE_PLATFORM_SDK_VERSION" -ge 37 ] || return 0

ADD_TO_WORK_DIR "$MODPATH/files" "system" "system/etc/init/unica.pass-storage.rc" 0 0 644 "u:object_r:system_file:s0"
