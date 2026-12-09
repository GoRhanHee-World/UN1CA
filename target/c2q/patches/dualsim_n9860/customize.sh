SKIPUNZIP=1

# 12-08 (I-237): the second SIM on the SM-N9860 Note20 Ultra 5G (Hong Kong/China, dual SIM). c2q runs the Korean
# single-SIM vendor (SM-N986N); target/y2q's dualsim_chn stays off here (target/c2q/patches/dualsim_chn/disable):
# its TGY files are S20 builds and libsec-ril.so differs on every model (I-230).
#
# MEASURED (a tester SM-N9860 TGY beta9 report, ops/inbox/a tester_135/): 50 rild tombstones, all
#   Region::LoadNetworkTypeCapability <- Region::IsNtcCountry <- QmiUimCache::UpdateUimStatus -> je_free SEGV.
#   readelf on the Korean N986N libsec-ril.so (2d109e4b): Region::mInstance is 8 bytes (one slot), followed by
#   EpdgManager::mInstance; stock SM-G9860 TGY has 16 (two slots). GetInstance has no bounds check, so slot 2's
#   UIM status reads EpdgManager's pointer as a Region. The same 8 vs 16 is checked below on the file we ship.
#   Korean hashes below: stock N986NKSSAHYH1 KOO (out/fw/SM-N986N_KOO). Its manifest, rilcommon.rc and cil
#   anchors are the ones dualsim_r8q edits (same counts).
#   Lu's SM-N9860 BRI (ops/inbox/lu_1426/last_recovery.log:390): ro.boot.em.model=SM-N9860.
# MEASURED 12-09 on stock SM-N9860 TGY N9860ZSUEHZE1 (the same build as a tester's phone; ops/i237/dl_n9860.sh, samfw AP,
#   ops/s20_series/extract_stock.sh): secril_config_svc, rild and libril_sem.so are byte-identical to SM-G9860 TGY's
#   (1dc73192, aea1ebaa, 1982006f), so the config service is the "dsds" one; libsec-ril.so is its own (e2c74e7d) with
#   Region::mInstance 16 bytes. a tester (XDA y2q #150, logs/c2q_a tester_20261209/) swapped these four by hand on beta9:
#   rild stopped crashing, SIM 1 got LTE data, but SIM 2 stayed unknown and the dual SIM menu greyed, as expected
#   without the manifest's second slot and the "dsds" config this module adds. SM-N9810 (c1q) not handled.
#
# Needs: $FW_DIR/SM-N9860_TGY/vendor/{bin/secril_config_svc,bin/hw/rild,lib64/libsec-ril.so,lib64/libril_sem.so}

case "$TARGET_CODENAME" in
    c2q) ;;
    *) LOG "- dualsim_n9860: c2q only"; return 0 ;;
esac

LOG_STEP_IN "- Second SIM on the SM-N9860"

_H="$FW_DIR/SM-N9860_TGY/vendor"
while read -r _F _S; do
    [ -f "$_H/$_F" ] || ABORT "[$TARGET_CODENAME] stock SM-N9860 TGY $_F is not at $_H (extract the N9860 TGY vendor first: ops/s20_series/extract_stock.sh <AP zip> SM-N9860_TGY vendor)"
    [ "$(sha256sum "$_H/$_F" | cut -d' ' -f1)" = "$_S" ]         || ABORT "[$TARGET_CODENAME] $_H/$_F is not the SM-N9860 TGY N9860ZSUEHZE1 file this was measured against"
done <<'EOF'
bin/secril_config_svc 1dc73192833d9c9d339d61b02acc40048d1f445c8a7dd17e52110ca61756c3e7
bin/hw/rild aea1ebaaecd9aa775c653ec2d701455208793f910a191606878f5fba553369d9
lib64/libsec-ril.so e2c74e7dd1b93bfe19ee893b2be3f9ef63b5aeff782fa5fd9b813558f4d8f2a1
lib64/libril_sem.so 1982006f314e3ea5d5684ea768dc22d37e90a7516223fc9bb6fac4e44438e16f
EOF
# The root cause: the file we ship must have the two-slot Region table (Korean 8 bytes, G9860 TGY 16).
_Z=$(readelf -Ws --wide "$_H/lib64/libsec-ril.so" | awk '$8 == "_ZN6Region9mInstanceE" { print $3 }')
[ "${_Z:-0}" -ge 16 ] 2>/dev/null \
    || ABORT "[$TARGET_CODENAME] SM-N9860 libsec-ril.so has Region::mInstance size '${_Z}' (want >= 16, two slots)"

while read -r _F _S; do
    [ "$(sha256sum "$WORK_DIR/vendor/$_F" | cut -d' ' -f1)" = "$_S" ] \
        || ABORT "[$TARGET_CODENAME] vendor $_F is not the SM-N986N file this was measured against"
done <<'EOF'
bin/secril_config_svc be1e470b16ae6e1a6e2bd72713a2a13a669d87175c39716f7315f6663b91e12f
bin/hw/rild ba727311943e8b0d3e1acad1bc4152f906bc92a58890a743eab9b65e87674111
lib64/libsec-ril.so 2d109e4b693f91ff1c955f1f571b909ca3858512d5fd1500c9d83a726d7c0d04
lib64/libril_sem.so a8106e73472e028a75422cbb233f7b72bf2dd45570ca2901d8b067ae53334479
EOF

# The N9860 config service under its own name, next to the Korean one.
_T=$(mktemp -d)
mkdir -p "$_T/vendor/bin"
cp -a "$_H/bin/secril_config_svc" "$_T/vendor/bin/secril_config_svc_ds"
ADD_TO_WORK_DIR "$_T" "vendor" "bin/secril_config_svc_ds" 0 2000 755 "u:object_r:vendor_secril_config_svc_exec:s0"
rm -rf "$_T"
cmp -s "$_H/bin/secril_config_svc" "$WORK_DIR/vendor/bin/secril_config_svc_ds" \
    || ABORT "[$TARGET_CODENAME] secril_config_svc_ds is not the stock SM-N9860 binary"

# sim_config moves from rilcommon's "on fs" to minsos_dualsim_n9860.rc.
_R="$WORK_DIR/vendor/etc/init/init.vendor.rilcommon.rc"
[ "$(grep -c '^    exec_start sim_config$' "$_R")" = 1 ] || ABORT "[$TARGET_CODENAME] rilcommon.rc does not start sim_config exactly once"
sed -i '/^on fs$/{N;/\n    exec_start sim_config$/d}' "$_R"
[ "$(grep -c 'exec_start sim_config' "$_R")" = 0 ] && grep -q '^service sim_config /vendor/bin/secril_config_svc SimConfig$' "$_R" \
    || ABORT "[$TARGET_CODENAME] rilcommon.rc still starts sim_config, or lost its definition"
ADD_TO_WORK_DIR "$MODPATH/files" "vendor" "etc/init/minsos_dualsim_n9860.rc" 0 0 644 "u:object_r:vendor_configs_file:s0"

# The second slot in the manifest (same edit as dualsim_chn and dualsim_r8q).
_M="$WORK_DIR/vendor/etc/vintf/manifest.xml"
[ "$(grep -c 'slot2\|epdgd2\|imsd2' "$_M")" = 0 ] || ABORT "[$TARGET_CODENAME] the manifest already declares a second slot"
[ "$(grep -c '^            <instance>slot1</instance>$' "$_M")" = 2 ] || ABORT "[$TARGET_CODENAME] expected two <instance>slot1 (ISehRadio, ISehBridge)"
sed -i \
    -e 's|^        <fqname>@1.2::ISap/slot1</fqname>$|&\n        <fqname>@1.2::ISap/slot2</fqname>|' \
    -e 's|^        <fqname>@1.5::IRadio/slot1</fqname>$|&\n        <fqname>@1.5::IRadio/slot2</fqname>|' \
    -e 's|^            <instance>slot1</instance>$|&\n            <instance>slot2</instance>|' \
    -e 's|^        <fqname>@2.2::ISehRadio/slot1</fqname>$|&\n        <fqname>@2.2::ISehRadio/slot2</fqname>|' \
    -e 's|^        <fqname>@2.0::ISehBridge/slot1</fqname>$|&\n        <fqname>@2.0::ISehBridge/slot2</fqname>|' \
    -e 's|^            <instance>epdgd</instance>$|&\n            <instance>epdgd2</instance>|' \
    -e 's|^            <instance>imsd</instance>$|&\n            <instance>imsd2</instance>|' \
    -e 's|^        <fqname>@2.0::ISehChannel/epdgd</fqname>$|&\n        <fqname>@2.0::ISehChannel/epdgd2</fqname>|' \
    -e 's|^        <fqname>@2.0::ISehChannel/imsd</fqname>$|&\n        <fqname>@2.0::ISehChannel/imsd2</fqname>|' \
    "$_M"
[ "$(grep -c 'slot2' "$_M")" = 6 ] && [ "$(grep -c 'epdgd2' "$_M")" = 2 ] && [ "$(grep -c 'imsd2' "$_M")" = 2 ] \
    || ABORT "[$TARGET_CODENAME] the manifest did not get every second-slot entry"

# The N9860 radio trio next to the Korean one, bound over it on the N9860 only (I-173 layout and labels).
for _E in vendor/minsos vendor/minsos/ril_n9860; do
    grep -q -F "$_E " "$WORK_DIR/configs/fs_config-vendor" || echo "$_E 0 2000 755 capabilities=0x0" >> "$WORK_DIR/configs/fs_config-vendor"
    grep -q -F "/$_E " "$WORK_DIR/configs/file_context-vendor" || echo "/$_E u:object_r:vendor_file:s0" >> "$WORK_DIR/configs/file_context-vendor"
done
_T=$(mktemp -d)
mkdir -p "$_T/vendor/minsos/ril_n9860"
while read -r _F _D _P _L; do
    _N=$(basename "$_F")
    cp -a "$_H/$_F" "$_T/vendor/minsos/ril_n9860/$_N"
    ADD_TO_WORK_DIR "$_T" "vendor" "minsos/ril_n9860/$_N" 0 "$_D" "$_P" "$_L"
    cmp -s "$_H/$_F" "$WORK_DIR/vendor/minsos/ril_n9860/$_N" \
        || ABORT "[$TARGET_CODENAME] vendor/minsos/ril_n9860/$_N is not the stock SM-N9860 file"
    grep -q "^vendor/minsos/ril_n9860/$_N " "$WORK_DIR/configs/fs_config-vendor" \
        || ABORT "[$TARGET_CODENAME] vendor/minsos/ril_n9860/$_N has no fs_config entry"
done <<'EOF'
bin/hw/rild 2000 755 u:object_r:rild_exec:s0
lib64/libsec-ril.so 0 644 u:object_r:vendor_file:s0
lib64/libril_sem.so 0 644 u:object_r:vendor_file:s0
EOF
rm -rf "$_T"
[ "$(grep -cE '^/vendor/minsos(/ril_n9860)? u:object_r:vendor_file:s0$' "$WORK_DIR/configs/file_context-vendor")" = 2 ] \
    || ABORT "[$TARGET_CODENAME] a /vendor/minsos folder has no label in file_context-vendor"

# init may mount on vendor directories only; the three binds are on files (same two grants as dualsim_chn).
_C="$WORK_DIR/vendor/etc/selinux/vendor_sepolicy.cil"
[ "$(grep -c '^(allow init_30_0 rild_exec (file (read getattr map execute open)))$' "$_C")" = 1 ] \
    || ABORT "[$TARGET_CODENAME] vendor_sepolicy.cil no longer has init's rild_exec rule - re-check the names"
grep -q 'mounton' <(grep -E '^\(allow init_30_0 (rild_exec|vendor_file_30_0) \(file ' "$_C") \
    && ABORT "[$TARGET_CODENAME] vendor_sepolicy.cil already lets init mount on these files"
printf '%s\n' '(allow init_30_0 rild_exec (file (mounton)))' '(allow init_30_0 vendor_file_30_0 (file (mounton)))' >> "$_C"
[ "$(grep -cE '^\(allow init_30_0 (rild_exec|vendor_file_30_0) \(file \(mounton\)\)\)$' "$_C")" = 2 ] \
    || ABORT "[$TARGET_CODENAME] the two mounton grants did not land in vendor_sepolicy.cil"
unset _H _F _S _Z _T _R _M _E _D _P _L _N _C
LOG_STEP_OUT
