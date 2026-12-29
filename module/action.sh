#!/system/bin/sh
# iQOO Z10x / vivo T4x 5G OriginOS 6 Flagship Unlock - KernelSU Action button
# Read-only status report: mounted INI overlay, optimized unlocks, system props, HAL.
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
MODEL_VIVO="$(getprop ro.vivo.product.model)"
MODEL_BBK="$(getprop ro.product.model.bbk)"
MODEL_STD="$(getprop ro.product.model)"
MODEL_DEVICE="$(getprop ro.product.device)"

REGION="Global"
case " $MODEL_BBK $MODEL_VIVO $MODEL_STD $MODEL_DEVICE " in
  *" V2445A "*|*" PD2445 "*|*" PD2445M "*|*" PD2445I "*) REGION="CN" ;;
esac

MODE_NAME="Monster Mode (iQOO Z10x)"
case " $MODEL_BBK $MODEL_VIVO $MODEL_STD $MODEL_DEVICE " in
  *" PD2445DF_EX "*) MODE_NAME="Boost Mode (vivo T4x 5G)" ;;
esac

echo "=============================================================="
echo " iQOO Z10x (Global/CN) / vivo T4x OriginOS 6 Flagship Unlock - Status"
echo "=============================================================="
echo "Model    : ${MODEL_STD:-?} (bbk=${MODEL_BBK:-?} vivo=${MODEL_VIVO:-?})"
echo "Region   : ${REGION}"
echo "Firmware : $(getprop ro.vivo.default.version)${REAL_VER:+ (real: $REAL_VER)}"
echo "Module   : ${MOD_VER:-unknown}"
echo "Mode name: ${MODE_NAME}  (iQOO = Monster Mode / vivo = Boost Mode)"

echo
echo "--- Mounted INI: $INI ---"
if [ -f "$INI" ]; then
  echo "sha256   : $(sha256sum "$INI" 2>/dev/null | awk '{print $1}')"
  echo "file     : $(ls -laZ "$INI" 2>/dev/null | awk '{print $1, $3, $4, $5}')"
  INI_REPORT="$(awk '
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
        if (k == "version")          spver = v
        if (k == "level")            splvl = v
        if (k == "lite")             splite = v
        if (k == "no_launcher_blur") spnolb = v
      } else if (sec == "[vivo.software.vehiclemovement]") {
        if (k == "support_auto")  vmauto = v
        if (k == "support_color") vmcolor = v
      } else if (sec == "[vivo.software.windowdeformblur]") {
        if (k == "support_blur") wdblur = v
      } else if (sec == "[vivo.software.immersive.v2]") {
        if (k == "vivo-support") imsup = v
      } else if (sec == "[vivo.software.upslide.back.hiboard]") {
        if (k == "is_support_realblur") ubreal = v
      }
    }
    function mark(ok) { return ok ? "OK" : "MISSING" }
    END {
      sp_ok = has_sp && spver == "3" && splvl == "1" && splite == "0" && spnolb == "true"
      vm_ok = has_vm && vmauto == "true"
      wd_ok = has_wd && wdblur == "0"
      im_ok = has_im && imsup == "1"
      ub_ok = has_ub && ubreal == "0"
      rt_ok = !has_rt
      vg_ok = !has_vg
      mb_ok = !has_mb
      sk_ok = !has_sk
      mm_ok = has_mm
      printf "space system : %s  (version=%s level=%s lite=%s no_launcher_blur=%s)\n", mark(sp_ok), (spver == "" ? "-" : spver), (splvl == "" ? "-" : splvl), (splite == "" ? "-" : splite), (spnolb == "" ? "-" : spnolb)
      printf "vehiclemove  : %s  (support_auto=%s support_color=%s)\n", mark(vm_ok), (vmauto == "" ? "-" : vmauto), (vmcolor == "" ? "-" : vmcolor)
      printf "windowdeform : %s  (support_blur=%s)\n", mark(wd_ok), (wdblur == "" ? "-" : wdblur)
      printf "realtimeblur : %s  (GPU-heavy section absent)\n", mark(rt_ok)
      printf "vglasseffect : %s  (GPU-heavy section absent)\n", mark(vg_ok)
      printf "motionblur   : %s  (GPU-heavy section absent)\n", mark(mb_ok)
      printf "immersive.v2 : %s  (vivo-support=%s)\n", mark(im_ok), (imsup == "" ? "-" : imsup)
      printf "upslide hib  : %s  (is_support_realblur=%s)\n", mark(ub_ok), (ubreal == "" ? "-" : ubreal)
      printf "monster/boost: %s  (Monster Mode iQOO / Boost Mode vivo T4x)\n", mark(mm_ok)
      printf "smartkeytap  : %s  (section absent)\n", mark(sk_ok)
      overlay_ok = sp_ok && vm_ok && wd_ok && im_ok && ub_ok && rt_ok && vg_ok && mb_ok && sk_ok && mm_ok
      printf "overlay active : %s\n", (overlay_ok ? "yes" : "no")
    }
  ' "$INI")"
  printf '%s\n' "$INI_REPORT"
  case "$INI_REPORT" in
    *"overlay active : yes"*) ;;
    *)
      echo
      echo "OVERLAY NOT ACTIVE: the mounted INI does not contain the optimized v2 unlock."
      echo "Install a KernelSU mount meta-module (tested: Hybrid Mount 6.3.0), reboot,"
      echo "and check this Action button again."
      ;;
  esac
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
echo "power_save_type  : $(settings get system power_save_type 2>/dev/null)  (5 = Monster/Boost Mode)"
echo "configstore pid  : $(pidof "$SERVICE_BIN" 2>/dev/null || echo not-running)"
echo "configstore ready: $(getprop vendor.vivoconfigstore.ready 2>/dev/null)"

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
