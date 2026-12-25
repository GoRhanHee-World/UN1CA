# shellcheck shell=bash
# Sourced by target/beyond*/installer/customize.sh

# The S10 keeps its CSC in /product, One UI 9 only looks in /optics and /prism, which the repartition leaves empty.
# platform/exynos9820/csc has the settings of CSC_OKR_S928NOKR6EZJ1 (Korea), and CSC_OXM_S926BOXMKEZL1,
# CSC_OWO_S926BOWOKEZL1, CSC_OLE_S926BOLEJEZK1 and CSC_OZS_S9260OZS6EZK1 (rest of the world), without the carrier
# apps and without the features the S10 does not have (eSIM, satellite, 5G SA).
# The S24 files have 5G only APNs that an LTE phone cannot use, so <Connections> of the Korean customer.xml files is from
# CSC_OKR_G975NOKR7HXJ2 and AT&T Mexico has its LTE APN.

# [
BUILD_CSC_IMAGE()
{
    local REGION="$1"
    local PARTITION="$2"
    local SIZE="$3"

    local CSC_DIR="$TMP_DIR/csc/$REGION"
    local FILE_CONTEXT="$CSC_DIR/file_context-$PARTITION"
    local FS_CONFIG="$CSC_DIR/fs_config-$PARTITION"
    local ENTRY LABEL MODE

    while IFS= read -r ENTRY; do
        # /system/etc/selinux/plat_file_contexts
        case "$ENTRY" in
            "optics/configs"*|"prism/etc/carriers"*) LABEL="vendor_configs_file" ;;
            "optics"*) LABEL="vendor_file" ;;
            *) LABEL="system_file" ;;
        esac

        MODE="644"
        [ -d "$CSC_DIR/$ENTRY" ] && MODE="755"
        [ -L "$CSC_DIR/$ENTRY" ] && MODE="777"

        echo "/${ENTRY//./\\.} u:object_r:$LABEL:s0" >> "$FILE_CONTEXT"
        # The root folder has no name in fs_config
        [[ "$ENTRY" == "$PARTITION" ]] && ENTRY=""
        echo "$ENTRY 0 0 $MODE capabilities=0x0" >> "$FS_CONFIG"
    done < <(cd "$CSC_DIR" && find "$PARTITION" | LC_ALL=C sort)

    echo "/$PARTITION/lost\+found u:object_r:rootfs:s0" >> "$FILE_CONTEXT"
    echo "$PARTITION/lost+found 0 0 700 capabilities=0x0" >> "$FS_CONFIG"

    LOG "- Building $REGION $PARTITION.img"
    EVAL "mkuserimg_mke2fs \"$CSC_DIR/$PARTITION\" \"$CSC_DIR/$PARTITION.img\" \"ext4\" \"$PARTITION\" \"$SIZE\" -j \"0\" -T \"1230735600\" -C \"$FS_CONFIG\" -L \"$PARTITION\" -M \"0\" --inode_size \"256\" \"$FILE_CONTEXT\"" || return 1

    rm -rf "${CSC_DIR:?}/$PARTITION" "$FILE_CONTEXT" "$FS_CONFIG"
}

# The S10 still has a sales code for each country and carrier (DBT, BTU, XEF...), now most of Europe is in EUX and EUY.
# Link the old codes to the new ones, with their own country. Carriers and countries without a CSC use a similar one.
ADD_OLD_SALES_CODES()
{
    local CARRIERS="$TMP_DIR/csc/$1/optics/configs/carriers/single"
    local OLD NEW COUNTRY

    while read -r OLD NEW COUNTRY; do
        [[ "$OLD" == "#"* ]] && continue

        if [ ! -d "$CARRIERS/$NEW" ] || [ -e "$CARRIERS/$OLD" ]; then
            LOGE "Invalid sales code entry: $OLD $NEW $COUNTRY"
            return 1
        fi

        mkdir -p "$CARRIERS/$OLD/conf"
        ln -s "../../$NEW/conf/system" "$CARRIERS/$OLD/conf/system"
        ln -s "../../$NEW/conf/omc.info" "$CARRIERS/$OLD/conf/omc.info"
        sed -e "s|<CountryISO>[^<]*<|<CountryISO>$COUNTRY<|" -e "s|<SalesCode>[^<]*<|<SalesCode>$OLD<|" \
            "$CARRIERS/$NEW/conf/customer.xml" > "$CARRIERS/$OLD/conf/customer.xml"

        mkdir -p "$TMP_DIR/csc/$1/prism/etc/carriers/single/$OLD"
        echo "$OLD" > "$TMP_DIR/csc/$1/prism/etc/carriers/single/$OLD/sales_code.dat"
    done < "$SRC_DIR/platform/exynos9820/csc/$1/aliases.txt"
}
# ]

LOG_STEP_IN "- Adding the CSC"
for i in "OKR" "OXM"; do
    mkdir -p "$TMP_DIR/csc/$i"
    cp -a "$SRC_DIR/platform/exynos9820/csc/$i/optics" "$SRC_DIR/platform/exynos9820/csc/$i/prism" "$TMP_DIR/csc/$i" || return 1

    if [ -f "$SRC_DIR/platform/exynos9820/csc/$i/aliases.txt" ]; then
        ADD_OLD_SALES_CODES "$i" || return 1
    fi

    BUILD_CSC_IMAGE "$i" "optics" "20971520" || return 1
    BUILD_CSC_IMAGE "$i" "prism" "8388608" || return 1
done
LOG_STEP_OUT

unset i
unset -f ADD_OLD_SALES_CODES BUILD_CSC_IMAGE
