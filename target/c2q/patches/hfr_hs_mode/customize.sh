# Read by scripts/internal/apply_modules.sh before this file is sourced.
# shellcheck disable=SC2034
SKIPUNZIP=1

# Ported from MinsOS (e6c0cebd1, I-234): with Adaptive refresh, every drop from
# 120 Hz to 60 Hz stuttered and flickered.
#
# The stock composer picks the panel mode by persist.sys.sf.hs_mode: != 0 takes
# fhd60hs (same HS timing as 120 Hz, seamless), 0 ends on fhd60ns, which on the
# S6E3HAC panel is a full mode set plus a VBIAS/OSC change. The stock One UI 5
# surfaceflinger set it to 1 at runtime in Adaptive; the One UI 9 donor no
# longer does, so it stays at the stock vendor value 0. WQHD has only NS modes,
# so it still takes them.

LOG_STEP_IN "- Seamless 120 -> 60 Hz in Adaptive"
_HS="$(GET_PROP "vendor" "persist.sys.sf.hs_mode")"
if [ "$_HS" = "1" ]; then
    LOG "- persist.sys.sf.hs_mode is already 1"
else
    SET_PROP "vendor" "persist.sys.sf.hs_mode" "1"
fi
unset _HS
LOG_STEP_OUT
