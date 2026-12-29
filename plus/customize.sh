#!/system/bin/sh
# iQOO Z10x Global / vivo T4x 5G (I2404 / V2437 / PD2445F_EX / PD2445DF_EX)
# OriginOS 6 Flagship Unlock - Plus
# KernelSU installer - v1.1.1-plus
# Base port: PhanTichROM's iQOO Z9 Turbo OriginOS 6 Flagship Unlock v1.0.6
#
# Base unlock (same as Base):
# - [vivo.software.spacesystem]      version=3, level=1, lite=0  (insert if absent)
# - [vivo.software.vehiclemovement]  support_auto=true          (preserve support_color etc.)
# - [vivo.software.smartkeybacktap]  drop the section if present
#
# Plus extras (mirroring Z9 stock INI values where the Z10x framework reads them):
# - [vivo.software.windowdeformblur]     support_blur = 1 (Z10x stock is 0)
# - [vivo.software.realtimeblur]         section present
# - [vivo.software.vglasseffect]         section present
# - [vivo.software.motionblur]           section present (needs motion_blur_state=1)
# - [vivo.software.immersive.v2]         vivo-support=1
# - [vivo.software.upslide.back.hiboard] section present
# - [vivo.software.monstermode]          section present

STOCK_SHA256="e2a00461572e5dbcbdead0be8ba743843881c865b402500c015975ea219d4309"
TARGET_BUILD="PD2445F_EX_A_16.1.20.1.W30.V000L1"

LIVE_INI="/vendor/etc/vivo_config.ini"
TARGET_INI="$MODPATH/system/vendor/etc/vivo_config.ini"

MODEL_BBK="$(getprop ro.product.model.bbk)"
MODEL_VIVO="$(getprop ro.vivo.product.model)"
ROM_VER="$(getprop ro.vivo.default.version)"
REAL_VER=""
if [ -f /data/adb/modules/block_vivo_ota/real-version ]; then
  REAL_VER="$(cat /data/adb/modules/block_vivo_ota/real-version 2>/dev/null)"
fi

ui_print "=============================================================="
ui_print " iQOO Z10x / vivo T4x 5G OriginOS 6 Flagship Unlock - Plus v1.1.1-plus"
ui_print " Target: Z10x / T4x (PD2445F_EX / PD2445DF_EX, OriginOS 6 Global)"
ui_print "=============================================================="
ui_print "- Device model : ${MODEL_VIVO:-$MODEL_BBK} (${MODEL_BBK})"
ui_print "- Firmware     : ${ROM_VER:-unknown}${REAL_VER:+ (real: $REAL_VER)}"

DEVICE_OK=0
case "$MODEL_BBK" in
  PD2445F_EX|PD2445DF_EX|PD2445BF_EX|PD2445_EX) DEVICE_OK=1 ;;
esac
case "$MODEL_VIVO" in
  PD2445F_EX|PD2445DF_EX|PD2445BF_EX|PD2445_EX) DEVICE_OK=1 ;;
esac
if [ "$DEVICE_OK" -ne 1 ]; then
  abort "! This module is only for iQOO Z10x (I2404) / vivo T4x 5G (V2437) (PD2445F_EX / PD2445DF_EX). Aborting."
fi

if [ ! -f "$LIVE_INI" ]; then
  abort "! $LIVE_INI not found on device. Aborting."
fi

LIVE_SHA="$(sha256sum "$LIVE_INI" 2>/dev/null | awk '{print $1}')"
ui_print "- Live INI SHA : ${LIVE_SHA:-unknown}"

# Patch the live vivo_config.ini without touching any hardware-specific section/keys.
patch_ini() {
  awk '
    function trim(s) {
      sub(/^[ \t\r]+/, "", s)
      sub(/[ \t\r]+$/, "", s)
      return s
    }
    function close_section() {
      if (sec == "[vivo.software.spacesystem]") {
        if (!sp_ver)   print "version=3"
        if (!sp_level) print "level=1"
        if (!sp_lite)  print "lite=0"
      } else if (sec == "[vivo.software.vehiclemovement]") {
        if (!vm_auto) print "support_auto=true"
      } else if (sec == "[vivo.software.windowdeformblur]") {
        if (!wd_blur) print "support_blur = 1"
      } else if (sec == "[vivo.software.immersive.v2]") {
        if (!im_support) print "vivo-support=1"
      }
    }
    {
      raw = $0
      t = trim(raw)
      if (t ~ /^\[.*\]$/) {
        close_section()
        sec = t
        sp_ver = 0; sp_level = 0; sp_lite = 0
        vm_auto = 0
        wd_blur = 0
        im_support = 0
        if (sec == "[vivo.software.spacesystem]")          sp_seen = 1
        if (sec == "[vivo.software.vehiclemovement]")      vm_seen = 1
        if (sec == "[vivo.software.windowdeformblur]")     wd_seen = 1
        if (sec == "[vivo.software.immersive.v2]")         im_seen = 1
        if (sec == "[vivo.software.realtimeblur]")         rt_seen = 1
        if (sec == "[vivo.software.vglasseffect]")         vg_seen = 1
        if (sec == "[vivo.software.motionblur]")           mb_seen = 1
        if (sec == "[vivo.software.monstermode]")          mm_seen = 1
        if (sec == "[vivo.software.upslide.back.hiboard]") ub_seen = 1
        if (sec == "[vivo.software.smartkeybacktap]") {
          sk_skip = 1
          next
        }
        sk_skip = 0
        print raw
        next
      }
      if (sk_skip) next
      eq = index(raw, "=")
      key = (eq > 0) ? trim(substr(raw, 1, eq - 1)) : ""
      if (sec == "[vivo.software.spacesystem]") {
        if (key == "version") { print "version=3"; sp_ver = 1; next }
        if (key == "level")   { print "level=1";   sp_level = 1; next }
        if (key == "lite")    { print "lite=0";    sp_lite = 1; next }
      } else if (sec == "[vivo.software.vehiclemovement]") {
        if (key == "support_auto") { print "support_auto=true"; vm_auto = 1; next }
      } else if (sec == "[vivo.software.windowdeformblur]") {
        if (key == "support_blur") { print "support_blur = 1"; wd_blur = 1; next }
      } else if (sec == "[vivo.software.immersive.v2]") {
        if (key == "vivo-support") { print "vivo-support=1"; im_support = 1; next }
      }
      print raw
    }
    END {
      close_section()
      if (!sp_seen) {
        print ""
        print "[vivo.software.spacesystem]"
        print "version=3"
        print "level=1"
        print "lite=0"
      }
      if (!vm_seen) {
        print ""
        print "[vivo.software.vehiclemovement]"
        print "support_auto=true"
      }
      if (!wd_seen) {
        print ""
        print "[vivo.software.windowdeformblur]"
        print "support_blur = 1"
      }
      if (!rt_seen) { print ""; print "[vivo.software.realtimeblur]" }
      if (!vg_seen) { print ""; print "[vivo.software.vglasseffect]" }
      if (!mb_seen) { print ""; print "[vivo.software.motionblur]" }
      if (!mm_seen) { print ""; print "[vivo.software.monstermode]" }
      if (!ub_seen) { print ""; print "[vivo.software.upslide.back.hiboard]" }
      if (!im_seen) {
        print ""
        print "[vivo.software.immersive.v2]"
        print "vivo-support=1"
      }
    }
  ' "$1" > "$2"
}

verify_ini() {
  awk '
    function trim(s) {
      sub(/^[ \t\r]+/, "", s)
      sub(/[ \t\r]+$/, "", s)
      return s
    }
    {
      t = trim($0)
      if (t ~ /^\[.*\]$/) {
        sec = t
        if (sec == "[vivo.software.smartkeybacktap]")          sk = 1
        if (sec == "[vivo.software.realtimeblur]")             rt = 1
        if (sec == "[vivo.software.vglasseffect]")             vg = 1
        if (sec == "[vivo.software.motionblur]")               mb = 1
        if (sec == "[vivo.software.monstermode]")              mm = 1
        if (sec == "[vivo.software.upslide.back.hiboard]")     ub = 1
        next
      }
      eq = index(t, "=")
      if (!eq) next
      k = trim(substr(t, 1, eq - 1))
      v = trim(substr(t, eq + 1))
      if (sec == "[vivo.software.spacesystem]" && k == "version" && v == "3") spver = 1
      if (sec == "[vivo.software.spacesystem]" && k == "level"   && v == "1") splvl = 1
      if (sec == "[vivo.software.spacesystem]" && k == "lite"    && v == "0") splite = 1
      if (sec == "[vivo.software.vehiclemovement]" && k == "support_auto" && v == "true") vmauto = 1
      if (sec == "[vivo.software.windowdeformblur]" && k == "support_blur" && v == "1") wdblur = 1
      if (sec == "[vivo.software.immersive.v2]" && k == "vivo-support" && v == "1") imsup = 1
    }
    END {
      if (spver && splvl && splite && vmauto && wdblur && imsup && rt && vg && mb && mm && ub && !sk) exit 0
      exit 1
    }
  ' "$1"
}

mkdir -p "$MODPATH/system/vendor/etc"

if [ "$LIVE_SHA" = "$STOCK_SHA256" ] && [ -s "$TARGET_INI" ]; then
  ui_print "- Matched stock $TARGET_BUILD INI: using pre-patched vivo_config.ini."
else
  ui_print "- Live INI differs from the known stock build; patching it in place..."
  TMP_INI="$MODPATH/vivo_config.ini.tmp"
  if ! patch_ini "$LIVE_INI" "$TMP_INI"; then
    rm -f "$TMP_INI"
    abort "! Failed to patch vivo_config.ini. Aborting."
  fi
  if [ ! -s "$TMP_INI" ]; then
    rm -f "$TMP_INI"
    abort "! Patched vivo_config.ini is empty. Aborting."
  fi
  mv -f "$TMP_INI" "$TARGET_INI" || abort "! Could not write $TARGET_INI. Aborting."
  ui_print "- Dynamic patch complete (all hardware sections preserved)."
fi

verify_ini "$TARGET_INI" || abort "! Patched vivo_config.ini failed verification. Aborting."
ui_print "- INI verified: base unlock + Plus UI/feature sections."

# Exact stock ownership, permissions, and SELinux context.
set_perm_recursive "$MODPATH/system/vendor/etc" 0 0 0755 0644 u:object_r:vendor_configs_file:s0
set_perm "$TARGET_INI" 0 0 0644 u:object_r:vendor_configs_file:s0
set_perm "$MODPATH/post-mount.sh" 0 0 0755
set_perm "$MODPATH/customize.sh" 0 0 0755
[ -f "$MODPATH/action.sh" ] && set_perm "$MODPATH/action.sh" 0 0 0755

META_OK=0
for m in hybrid_mount meta-hybrid_mount meta-magic_mount magic_mount mountify; do
  if [ -d "/data/adb/modules/$m" ]; then
    META_OK=1
    break
  fi
done
if [ "$META_OK" -ne 1 ]; then
  ui_print "! No known KernelSU meta-module (Hybrid Mount / Magic Mount) found."
  ui_print "! system.prop tweaks will apply, but vivo_config.ini needs a meta-module to mount."
fi

ui_print "- Queued 6 systemless props in system.prop"
ui_print "- Base: SpaceSystem v3/level=1/lite=0, VehicleMovement support_auto=true"
ui_print "- Plus: windowdeformblur support_blur=1, realtimeblur, vglasseffect,"
ui_print "        motionblur, immersive.v2 vivo-support=1, upslide.back.hiboard, monstermode"
ui_print "- post-mount.sh will refresh the configstore HAL before zygote on boot"
ui_print "- KernelSU Action button (action.sh) shows live overlay/props/HAL status"
ui_print "- Reboot (or a soft reboot that re-runs post-mount) to apply."
