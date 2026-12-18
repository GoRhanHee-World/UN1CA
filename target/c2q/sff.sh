# Copyright (c) 2025 Salvo Giangreco
# SPDX-License-Identifier: GPL-3.0-or-later

# SEC Floating Feature configuration file for Galaxy Note20 Ultra (SnapDragon) (c2q)

# Enable AOD live clock
SEC_FLOATING_FEATURE_FRAMEWORK_CONFIG_AOD_ITEM=activeclock=7,aodversion=7,clocktransition,coverboldfont

# Set default HFR Refresh Rate
SEC_FLOATING_FEATURE_LCD_CONFIG_HFR_DEFAULT_REFRESH_RATE=120

# Enable seamless refresh rate feature
SEC_FLOATING_FEATURE_LCD_CONFIG_HFR_MODE=2

# Enable extra brightness feature
SEC_FLOATING_FEATURE_LCD_SUPPORT_EXTRA_BRIGHTNESS=TRUE

# Charging
SEC_FLOATING_FEATURE_SETTINGS_CONFIG_ELECTRIC_RATED_VALUE=DC 9 V; 2.77 A

# Legacy biometric HAL selection is handled by the SM8250 framework patch.
SEC_FLOATING_FEATURE_COMMON_CONFIG_DEVICE_MANUFACTURING_TYPE=in_house

# The One UI 9 AirCommand maps the first token to the pen model (sticky, builtin,
# anything else is NONBLE). The stock Note20 "canvas" value made it NONBLE and
# AirCommand crashed whenever the pen was taken out (MinsOS I-223).
SEC_FLOATING_FEATURE_COMMON_CONFIG_BLE_SPEN_SPEC=builtin,button,airmotion

# The stock list names mfhdr/llhdr arcsoft v3, which the One UI 9 camera app does
# not know (low-light HDR shots closed the camera, MinsOS I-226). The stock v3
# libraries export every v1 symbol, so declare v1. image_codec is set by the
# legacy patch from the source firmware.
SEC_FLOATING_FEATURE_CAMERA_CONFIG_VENDOR_LIB_INFO=beauty.samsung.v4,face_landmark.arcsoft.v2_1,facial_attribute.samsung.v1,super_resolution.arcsoft.v2_1,super_night.mpi.v2,event_detection.samsung.v2,food.samsung.v1,selfie_correction.samsung.v1,mfhdr.arcsoft.v1,llhdr.arcsoft.v1,swuwdc.arcsoft.v1,human_tracking.arcsoft.v2_1,single_bokeh.samsung.v2,human_segmentation.samsung.v2,smart_scan.samsung.v2,dual_bokeh.samsung.v1_1,image_enhance.arcsoft.v1,high_res.arcsoft.v1,localtm.samsung.v1_1,scene_detection.samsung.v1,all_in_focus.arcsoft.v1,single_in_focus.samsung.v1
