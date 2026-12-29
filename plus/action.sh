#!/system/bin/sh
# iQOO Z10x / vivo T4x OriginOS 6 Flagship Unlock (Plus) - KernelSU Action button
# Read-only status report: mounted INI overlay, unlocks, system props, configstore HAL.
# The INI itself is re-read by post-mount.sh at boot; a running Android caches feature
# flags in zygote/app processes, so changes only fully apply after a reboot.

MODDIR="${0%/*}"
if [ ! -f "$MODDIR/module.prop" ]; then
  MODDIR="/data/adb/modules/z10x_originos6_flagship_unlock"
fi

INI="/vendor/etc/vivo_config.ini"
SERVICE_BIN="vendor.vivo.hardware.configstore@1.0-service"

REAL_VER="$(cat /data/adb/modules/block_vivo_ota/real-version 2>/dev/null)"
MOD_VER="$(grep '^version=' "$MODDIR/module.prop" 2>/dev/null | cut -d= -f2-)"

echo "=============================================================="
echo " iQOO Z10x / vivo T4x OriginOS 6 Flagship Unlock (Plus) - Status"
echo "=============================================================="
echo "Model    : $(getprop ro.vivo.product.model) / $(getprop ro.product.model.bbk)"
echo "Firmware : $(getprop ro.vivo.default.version)${REAL_VER:+ (real: $REAL_VER)}"
echo "Module   : ${MOD_VER:-unknown}"

echo
echo "--- Mounted INI: $INI ---"
if [ -f "$INI" ]; then
  echo "sha256   : $(sha256sum "$INI" 2>/dev/null | awk '{print $1}')"
  echo "file     : $(ls -laZ "$INI" 2>/dev/null | awk '{print $1, $3, $4, $5}')"
  awk '
    function trim(s) { sub(/^[ \t\r]+/, "", s); sub(/[ \t\r]+$/, "", s); return s }
    {
      t = trim($0)
      if (t ~ /^\[.*\]$/) {
        sec = t
        if (sec == "[vivo.software.spacesystem]")          has_sp = 1
        if (sec == "[vivo.software.vehiclemovement]")      has_vm = 1
        if (sec == "[vivo.software.windowdeformblur]")     has_wd = 1
        if (sec == "[vivo.software.realtimeblur]")         has_rt = 1
        if (sec == "[vivo.software.vglasseffect]")         has_vg = 1
        if (sec == "[vivo.software.motionblur]")           has_mb = 1
        if (sec == "[vivo.software.immersive.v2]")         has_im = 1
        if (sec == "[vivo.software.upslide.back.hiboard]") has_ub = 1
        if (sec == "[vivo.software.monstermode]")          has_mm = 1
        if (sec == "[vivo.software.smartkeybacktap]")      has_sk = 1
        next
      }
      eq = index(t, "=")
      if (!eq) next
      k = trim(substr(t, 1, eq - 1)); v = trim(substr(t, eq + 1))
      if (sec == "[vivo.software.spacesystem]") {
        if (k == "version") spver = v
        if (k == "level")   splvl = v
        if (k == "lite")    splite = v
      } else if (sec == "[vivo.software.vehiclemovement]") {
        if (k == "support_auto")  vmauto = v
        if (k == "support_color") vmcolor = v
      } else if (sec == "[vivo.software.windowdeformblur]") {
        if (k == "support_blur") wdblur = v
      } else if (sec == "[vivo.software.immersive.v2]") {
        if (k == "vivo-support") imsup = v
      }
    }
    function mark(ok) { return ok ? "OK" : "MISSING" }
    END {
      printf "space system : %s  (version=%s level=%s lite=%s)\n", mark(has_sp && spver == "3" && splvl == "1" && splite == "0"), (spver == "" ? "-" : spver), (splvl == "" ? "-" : splvl), (splite == "" ? "-" : splite)
      printf "vehiclemove  : %s  (support_auto=%s support_color=%s)\n", mark(has_vm && vmauto == "true"), (vmauto == "" ? "-" : vmauto), (vmcolor == "" ? "-" : vmcolor)
      printf "windowdeform : %s  (support_blur=%s)\n", mark(has_wd && wdblur == "1"), (wdblur == "" ? "-" : wdblur)
      printf "realtimeblur : %s  (section %s)\n", mark(has_rt), (has_rt ? "present" : "absent")
      printf "vglasseffect : %s  (section %s)\n", mark(has_vg), (has_vg ? "present" : "absent")
      printf "motionblur   : %s  (section %s)\n", mark(has_mb), (has_mb ? "present" : "absent")
      printf "immersive.v2 : %s  (vivo-support=%s)\n", mark(has_im && imsup == "1"), (imsup == "" ? "-" : imsup)
      printf "upslide hib  : %s  (section %s)\n", mark(has_ub), (has_ub ? "present" : "absent")
      printf "monstermode  : %s  (section %s)\n", mark(has_mm), (has_mm ? "present" : "absent")
      printf "smartkeytap  : %s  (section %s)\n", mark(!has_sk), (has_sk ? "present" : "absent")
    }
  ' "$INI"
else
  echo "MISSING: $INI not found"
fi

echo
echo "--- system.prop keys ---"
for p in \
  persist.vivo.feature.super_performance_support \
  persist.vivo.audio.feature.uselowlatency.enable \
  ro.vivo.user_refresh_rate_mode \
  debug.graphics.game_default_frame_rate.disabled \
  persist.vivo.multiwindow_rotatevalid \
  ro.vivo.livetext.cutout.version
do
  echo "$p=$(getprop "$p")"
done

echo
echo "--- Feature settings / Configstore HAL ---"
echo "motion_blur_state : $(settings get system motion_blur_state 2>/dev/null)"
echo "configstore pid   : $(pidof "$SERVICE_BIN" 2>/dev/null || echo not-running)"
echo "configstore ready : $(getprop vendor.vivoconfigstore.ready 2>/dev/null)"

echo
echo "--- post-mount.log (last 12 lines) ---"
if [ -f "$MODDIR/post-mount.log" ]; then
  tail -n 12 "$MODDIR/post-mount.log"
else
  echo "(no log yet - reboot once after installing)"
fi

echo
echo "Note: post-mount.sh reloads configstore at boot. Feature flags cached by"
echo "zygote/SystemUI/Launcher only refresh after a reboot or soft reboot."
