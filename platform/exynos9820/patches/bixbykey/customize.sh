DECODE_APK "system" "system/priv-app/SecSettings/SecSettings.apk"

while IFS= read -r f; do
    f="${f//$MODPATH\/SecSettings.apk\//}"

    if [ ! -f "$APKTOOL_DIR/system/priv-app/SecSettings/SecSettings.apk/$f" ] || \
            [[ "$f" != *".xml" ]]; then
        LOG "- Adding \"$f\" to /system/system/priv-app/SecSettings.apk"
        EVAL "mkdir -p \"$(dirname "$APKTOOL_DIR/system/priv-app/SecSettings/SecSettings.apk/$f")\""
        EVAL "cp -a \"$MODPATH/SecSettings.apk/${f//\$/\\$}\" \"$APKTOOL_DIR/system/priv-app/SecSettings/SecSettings.apk/${f//\$/\\$}\""
    else
        LOG "- Patching \"$f\" in /system/system/priv-app/SecSettings.apk"
        if [[ "$f" == *"res/values"* ]]; then
            PATCH_INST="/<\/resources>/i"
            CONTENT="$(sed -e "/?xml/d" -e "/resources>/d" "$MODPATH/SecSettings.apk/$f")"
        else
            PATCH_INST="$(head -n 1 "$MODPATH/SecSettings.apk/$f")"
            CONTENT="$(tail -n +2 "$MODPATH/SecSettings.apk/$f")"
        fi
        CONTENT="$(sed -e "s/\"/\\\\\"/g" -e "s/\\$/\\\\$/g" -e "s/ /\\\ /g" -e "s/\\\\n/\\\\\\\\\n/g" <<< "$CONTENT")"
        CONTENT="$(sed -E ':a;N;$!ba;s/\r{0,1}\n/\\n/g' <<< "$CONTENT")"
        EVAL "sed -i \"$PATCH_INST $CONTENT\" \"$APKTOOL_DIR/system/priv-app/SecSettings/SecSettings.apk/$f\""
    fi
done < <(find "$MODPATH/SecSettings.apk" -type f)

unset PATCH_INST CONTENT

# Bixby key: clean up the Function key screen
# The loop above already copied the Bixby smali files and inserted the "Bixby button"
# category into res/xml/sec_function_key_settings.xml. Here we drop the long press and
# "How to power off your phone" rows and close the "Power button" category.
LOG "- Cleaning up Function key screen (long press, power off tips)"
sed -i \
    -e '/function_key_long_press/d' \
    -e '/tips_for_power_off/d' \
    -e '/SecInsetCategoryPreference/d' \
    -e '/short_press_dedicated_app/,/<\/SecSwitchPreferenceScreen>/{/<\/SecSwitchPreferenceScreen>/a\    </PreferenceCategory>' \
    -e '}' \
    "$APKTOOL_DIR/system/priv-app/SecSettings/SecSettings.apk/res/xml/sec_function_key_settings.xml"

# The stock screen looks up the power off row removed above
SMALI_PATCH "system" "system/priv-app/SecSettings/SecSettings.apk" \
    "smali_classes3/com/samsung/android/settings/usefulfeature/functionkey/FunctionKeySettings.smali" "strip" \
    'onAttach(Landroid/content/Context;)V'

# The double press screens are the side button ones with their own setting keys. They are generated from the
# source app because copies break with every new source firmware (resource IDs and method signatures change).
LOG "- Generating the Bixby key double press screens"
BIXBY_KEY_HELPER="Lcom/samsung/android/settings/usefulfeature/functionkey/BixbyKeyHelper;"
FUNCTION_KEY_PATH="$(find "$APKTOOL_DIR/system/priv-app/SecSettings/SecSettings.apk" -type f \
    -path "*/functionkey/FunctionKeySettings.smali" -printf "%h" -quit)"
for f in "$FUNCTION_KEY_PATH/FunctionKey"{AppGridView,ApplicationPreferenceController,DoublePress,SettingsProvider,Utils}*.smali; do
    sed -E \
        -e "s#/FunctionKey(AppGridView|ApplicationPreferenceController|DoublePress|SettingsProvider|Utils)#/BixbyKey\1#g" \
        -e "/^\.super|<init>\(\)V/s#/FunctionKeyItemSettings;#/BixbyKeyItemSettings;#" \
        -e "s#\"function_key_config_#\"bixby_key_config_#" \
        -e "s#\"(lcd_curtain|pwrkey_owner_status)\"#\"bixby_key_\1_unused\"#" \
        -e "/ContentProviderClient;->call\(/s#invoke-virtual#invoke-static#" \
        -e "s#(Landroid/content/ContentProviderClient;)->call\(#$BIXBY_KEY_HELPER->call(\1#" \
        -e "s#Landroid/provider/Settings.Global;->getInt\(#$BIXBY_KEY_HELPER->getInt(#" \
        -e "s#[^ ]+/UsefulfeatureUtils;->migrationFunctionKeyDB\(#$BIXBY_KEY_HELPER->setDefault(#" \
        -e "s#[^ ]+/UsefulfeatureUtils;->setSideKeyCustomizationInfo\(#$BIXBY_KEY_HELPER->syncKeyInfo(#" \
        "$f" > "${f/FunctionKey/BixbyKey}"
done

# A mismatch with the source app has to stop the build, on the phone it would crash Settings
for f in "call" "getInt" "setDefault" "syncKeyInfo"; do
    if ! grep -q "BixbyKeyHelper;->$f(" "$FUNCTION_KEY_PATH/BixbyKey"*.smali; then
        ABORT "The side button screens of the source app no longer need BixbyKeyHelper.$f"
    fi
done
while IFS= read -r f; do
    if ! grep -q -s -F " ${f#*;->}" \
            "$APKTOOL_DIR/system/priv-app/SecSettings/SecSettings.apk/"smali*"/$(cut -d ";" -f 1 <<< "${f#L}").smali"; then
        ABORT "Not found in the source app: $f"
    fi
done < <(grep -E -h -o "L(androidx|com/(samsung/)?android/settings(lib)?)/[^ ;]+;->[^ ]+" \
    "$FUNCTION_KEY_PATH/BixbyKey"{Helper,ItemSettings,ShortPress}*.smali | sort -u)

unset BIXBY_KEY_HELPER FUNCTION_KEY_PATH

LOG "- Setting key code 703 to VOICE_ASSIST"
sed -i "s/WINK/VOICE_ASSIST/g" "$WORK_DIR/system/system/usr/keylayout/Generic_internal.kl"

# The S26 Bixby app crashes on every boot when the device has Bixby but no side key.
# The flag also changes the power button, so only report it as supported to Bixby.
LOG "- Reporting side key support to the Bixby app"
DECODE_APK "system" "system/framework/framework.jar"
SMALI_PATCH "system" "system/framework/framework.jar" \
    "smali_classes6/com/samsung/android/feature/SemFloatingFeature.smali" "replace" \
    "getInstance()Lcom/samsung/android/feature/SemFloatingFeature;" \
    '.locals 1' \
    '.locals 4' \
    > /dev/null
SMALI_PATCH "system" "system/framework/framework.jar" \
    "smali_classes6/com/samsung/android/feature/SemFloatingFeature.smali" "replace" \
    "getInstance()Lcom/samsung/android/feature/SemFloatingFeature;" \
    'return-object v0' \
    '    const-string v1, "com.samsung.android.bixby.agent"\n\n    invoke-static {}, Landroid/app/ActivityThread;->currentPackageName()Ljava/lang/String;\n\n    move-result-object v2\n\n    invoke-virtual {v1, v2}, Ljava/lang/String;->equals(Ljava/lang/Object;)Z\n\n    move-result v1\n\n    if-eqz v1, :cond_0\n\n    iget-object v1, v0, Lcom/samsung/android/feature/SemFloatingFeature;->mFeatureList:Ljava/util/Hashtable;\n\n    const-string v2, "SEC_FLOATING_FEATURE_SETTINGS_SUPPORT_FUNCTION_KEY_MENU"\n\n    const-string v3, "TRUE"\n\n    invoke-virtual {v1, v2, v3}, Ljava/util/Hashtable;->put(Ljava/lang/Object;Ljava/lang/Object;)Ljava/lang/Object;\n\n    :cond_0\n    return-object v0' \
    > /dev/null
