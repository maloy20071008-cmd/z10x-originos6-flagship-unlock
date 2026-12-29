#!/system/bin/sh
# iQOO Z10x Global / CN / vivo T4x 5G (I2404 / V2445A / V2437 / PD2445F_EX / PD2445DF_EX / PD2445)
# OriginOS 6 Flagship Unlock - single optimized build
# KernelSU installer - v2.1.0
# Ported from PhanTichROM's iQOO Z9 Turbo OriginOS 6 Flagship Unlock v1.0.6
#
# Core unlock:
# - [vivo.software.spacesystem]      version=3, level=1, lite=0,
#                                    no_launcher_blur=true (static recents/system blur, no dynamic launcher blur)
# - [vivo.software.vehiclemovement]  support_auto=true          (preserve support_color etc.)
# - [vivo.software.monstermode]      section present            (iQOO Monster Mode / vivo T4x Boost Mode)
# - [vivo.software.immersive.v2]     vivo-support=1
# - [vivo.software.upslide.back.hiboard] section + is_support_realblur=0 (no dynamic blur)
# - [vivo.software.smartkeybacktap]  drop the section if present
#
# Optimized / stripped GPU-heavy extras:
# - [vivo.software.windowdeformblur] support_blur = 0 (stock value, explicitly enforced)
# - [vivo.software.realtimeblur]     dropped if present (legacy Plus / foreign build)
# - [vivo.software.vglasseffect]     dropped if present
# - [vivo.software.motionblur]       dropped if present

STOCK_SHA256="e2a00461572e5dbcbdead0be8ba743843881c865b402500c015975ea219d4309"
PREV_BASE_SHA256="4878d1322d5da4afdd2abba1dc7dc4e8f53a459c6f4a5822d94d2d97a551e34a"
PREV_PLUS_SHA256="9d937d770cedfa7235abf0fde5d98057f024c6f382517892006bacc269111ca6"
TARGET_BUILD="PD2445F_EX_A_16.1.20.1.W30.V000L1"

LIVE_INI="/vendor/etc/vivo_config.ini"
TARGET_INI="$MODPATH/system/vendor/etc/vivo_config.ini"

MODEL_BBK="$(getprop ro.product.model.bbk)"
MODEL_VIVO="$(getprop ro.vivo.product.model)"
MODEL_STD="$(getprop ro.product.model)"
MODEL_DEVICE="$(getprop ro.product.device)"
ROM_VER="$(getprop ro.vivo.default.version)"
REAL_VER=""
if [ -f /data/adb/modules/block_vivo_ota/real-version ]; then
  REAL_VER="$(cat /data/adb/modules/block_vivo_ota/real-version 2>/dev/null)"
fi

REGION="Global"
case " $MODEL_BBK $MODEL_VIVO $MODEL_STD $MODEL_DEVICE " in
  *" V2445A "*|*" PD2445 "*|*" PD2445M "*|*" PD2445I "*) REGION="CN" ;;
esac

MODE_NAME="Monster Mode"
case " $MODEL_BBK $MODEL_VIVO $MODEL_STD $MODEL_DEVICE " in
  *" PD2445DF_EX "*) MODE_NAME="Boost Mode" ;;
esac

ui_print "=============================================================="
ui_print " iQOO Z10x (Global/CN) / vivo T4x 5G OriginOS 6 Flagship Unlock v2.1.0"
ui_print " Target: Z10x Global (I2404) / Z10x CN (V2445A) / T4x 5G (V2437)"
ui_print " Single optimized build - iQOO Monster Mode / vivo Boost Mode"
ui_print "=============================================================="
ui_print "- Device model : ${MODEL_STD:-${MODEL_VIVO:-$MODEL_BBK}} (${MODEL_BBK:-$MODEL_VIVO})"
ui_print "- Region       : ${REGION}"
ui_print "- Firmware     : ${ROM_VER:-unknown}${REAL_VER:+ (real: $REAL_VER)}"
ui_print "- Mode branding: ${MODE_NAME} detected (iQOO = Monster Mode / vivo = Boost Mode)"

DEVICE_OK=0
case " $MODEL_BBK $MODEL_VIVO $MODEL_STD " in
  *" PD2445F_EX "*|*" PD2445DF_EX "*|*" PD2445BF_EX "*|*" PD2445_EX "*|\
  *" I2404 "*|*" V2437 "*|*" PD2445 "*|*" PD2445M "*|*" PD2445I "*|*" V2445A "*)
    DEVICE_OK=1 ;;
esac
if [ "$DEVICE_OK" -ne 1 ]; then
  abort "! This module is only for iQOO Z10x (I2404 / V2445A) / vivo T4x 5G (V2437) (PD2445F_EX / PD2445DF_EX / PD2445 CN). Aborting."
fi

if [ ! -f "$LIVE_INI" ]; then
  abort "! $LIVE_INI not found on device. Aborting."
fi

LIVE_SHA="$(sha256sum "$LIVE_INI" 2>/dev/null | awk '{print $1}')"
ui_print "- Live INI SHA : ${LIVE_SHA:-unknown}"

# Patch the live vivo_config.ini without touching hardware-specific sections/keys.
# The output is canonical: managed sections are normalized, legacy/GPU-heavy blur
# sections are stripped, and all unrelated sections are preserved verbatim.
patch_ini() {
  awk '
    function trim(s) {
      sub(/^[ \t\r]+/, "", s)
      sub(/[ \t\r]+$/, "", s)
      return s
    }
    function out(s) {
      print s
      started = 1
      last_blank = (s == "")
    }
    function flush_blanks() {
      while (pending_blank > 0) {
        out("")
        pending_blank--
      }
    }
    function is_drop(s) {
      return s == "[vivo.software.smartkeybacktap]" ||
             s == "[vivo.software.realtimeblur]" ||
             s == "[vivo.software.vglasseffect]" ||
             s == "[vivo.software.motionblur]"
    }
    function close_section() {
      if (sec == "[vivo.software.spacesystem]") {
        if (!sp_ver)   out("version=3")
        if (!sp_level) out("level=1")
        if (!sp_lite)  out("lite=0")
        if (!sp_nolb)  out("no_launcher_blur=true")
      } else if (sec == "[vivo.software.vehiclemovement]") {
        if (!vm_auto) out("support_auto=true")
      } else if (sec == "[vivo.software.windowdeformblur]") {
        if (!wd_blur) out("support_blur = 0")
      } else if (sec == "[vivo.software.immersive.v2]") {
        if (!im_sup) out("vivo-support=1")
      } else if (sec == "[vivo.software.upslide.back.hiboard]") {
        if (!ub_realblur) out("is_support_realblur=0")
      }
    }
    function append_header(h) {
      if (started && !last_blank) out("")
      out(h)
    }
    BEGIN {
      started = 0
      last_blank = 0
      pending_blank = 0
      skip = 0
      sec = ""
    }
    {
      raw = $0
      t = trim(raw)
      if (t ~ /^\[.*\]$/) {
        close_section()
        flush_blanks()
        sec = t
        skip = 0
        sp_ver = 0; sp_level = 0; sp_lite = 0; sp_nolb = 0
        vm_auto = 0
        wd_blur = 0
        im_sup = 0
        ub_realblur = 0
        if (is_drop(sec)) {
          skip = 1
          next
        }
        if (sec == "[vivo.software.spacesystem]")            sp_seen = 1
        if (sec == "[vivo.software.vehiclemovement]")        vm_seen = 1
        if (sec == "[vivo.software.windowdeformblur]")       wd_seen = 1
        if (sec == "[vivo.software.immersive.v2]")           im_seen = 1
        if (sec == "[vivo.software.upslide.back.hiboard]")   ub_seen = 1
        if (sec == "[vivo.software.monstermode]")            mm_seen = 1
        out(raw)
        next
      }
      if (skip) next
      if (t == "") {
        pending_blank++
        next
      }
      flush_blanks()
      eq = index(raw, "=")
      key = (eq > 0) ? trim(substr(raw, 1, eq - 1)) : ""
      if (sec == "[vivo.software.spacesystem]") {
        if (key == "version")          { out("version=3"); sp_ver = 1; next }
        if (key == "level")            { out("level=1");   sp_level = 1; next }
        if (key == "lite")             { out("lite=0");    sp_lite = 1; next }
        if (key == "no_launcher_blur") { out("no_launcher_blur=true"); sp_nolb = 1; next }
      } else if (sec == "[vivo.software.vehiclemovement]") {
        if (key == "support_auto") { out("support_auto=true"); vm_auto = 1; next }
      } else if (sec == "[vivo.software.windowdeformblur]") {
        if (key == "support_blur") { out("support_blur = 0"); wd_blur = 1; next }
      } else if (sec == "[vivo.software.immersive.v2]") {
        if (key == "vivo-support") { out("vivo-support=1"); im_sup = 1; next }
      } else if (sec == "[vivo.software.upslide.back.hiboard]") {
        if (key == "is_support_realblur") { out("is_support_realblur=0"); ub_realblur = 1; next }
      }
      out(raw)
    }
    END {
      close_section()
      flush_blanks()
      if (!sp_seen) {
        append_header("[vivo.software.spacesystem]")
        out("version=3")
        out("level=1")
        out("lite=0")
        out("no_launcher_blur=true")
      }
      if (!mm_seen) {
        append_header("[vivo.software.monstermode]")
      }
      if (!ub_seen) {
        append_header("[vivo.software.upslide.back.hiboard]")
        out("is_support_realblur=0")
      }
      if (!im_seen) {
        append_header("[vivo.software.immersive.v2]")
        out("vivo-support=1")
      }
      if (!vm_seen) {
        append_header("[vivo.software.vehiclemovement]")
        out("support_auto=true")
      }
      if (!wd_seen) {
        append_header("[vivo.software.windowdeformblur]")
        out("support_blur = 0")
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
        if (sec == "[vivo.software.smartkeybacktap]")          has_sk = 1
        if (sec == "[vivo.software.realtimeblur]")             has_rt = 1
        if (sec == "[vivo.software.vglasseffect]")             has_vg = 1
        if (sec == "[vivo.software.motionblur]")               has_mb = 1
        if (sec == "[vivo.software.monstermode]")              has_mm = 1
        if (sec == "[vivo.software.upslide.back.hiboard]")     has_ub = 1
        if (sec == "[vivo.software.immersive.v2]")             has_im = 1
        if (sec == "[vivo.software.windowdeformblur]")         has_wd = 1
        next
      }
      eq = index(t, "=")
      if (!eq) next
      k = trim(substr(t, 1, eq - 1))
      v = trim(substr(t, eq + 1))
      if (sec == "[vivo.software.spacesystem]" && k == "version"          && v == "3")    spver = 1
      if (sec == "[vivo.software.spacesystem]" && k == "level"            && v == "1")    splvl = 1
      if (sec == "[vivo.software.spacesystem]" && k == "lite"             && v == "0")    splite = 1
      if (sec == "[vivo.software.spacesystem]" && k == "no_launcher_blur" && v == "true") spnolb = 1
      if (sec == "[vivo.software.vehiclemovement]" && k == "support_auto" && v == "true") vmauto = 1
      if (sec == "[vivo.software.windowdeformblur]" && k == "support_blur" && v == "0")   wdzero = 1
      if (sec == "[vivo.software.immersive.v2]" && k == "vivo-support"   && v == "1")    imsup = 1
      if (sec == "[vivo.software.upslide.back.hiboard]" && k == "is_support_realblur" && v == "0") ubreal = 1
    }
    END {
      if (spver && splvl && splite && spnolb && vmauto && wdzero && imsup && ubreal && has_mm && has_ub && has_im && has_wd && !has_sk && !has_rt && !has_vg && !has_mb) exit 0
      exit 1
    }
  ' "$1"
}

mkdir -p "$MODPATH/system/vendor/etc"

if [ "$LIVE_SHA" = "$STOCK_SHA256" ] && [ -s "$TARGET_INI" ]; then
  ui_print "- Matched stock $TARGET_BUILD INI: using pre-patched optimized vivo_config.ini."
else
  if [ "$LIVE_SHA" = "$PREV_BASE_SHA256" ] || [ "$LIVE_SHA" = "$PREV_PLUS_SHA256" ]; then
    ui_print "- Detected previous Base/Plus module INI: normalizing to optimized INI..."
  else
    ui_print "- Live INI differs from the known stock build: patching it in place..."
  fi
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
  ui_print "- Dynamic patch complete (hardware/unknown sections preserved, legacy blur extras stripped)."
fi

verify_ini "$TARGET_INI" || abort "! Patched vivo_config.ini failed verification. Aborting."
ui_print "- INI verified: optimized unlock (SpaceSystem v3/level=1/lite=0, launcher dynamic blur off, VehicleMovement auto, Monster/Boost Mode, immersive.v2, HiBoard upslide)."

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
  ui_print "! Install Hybrid Mount (tested: Hybrid Mount 6.3.0) or another supported meta-module."
fi

ui_print "- Queued 6 systemless props in system.prop"
ui_print "- SpaceSystem v3/level=1/lite=0 + no_launcher_blur=true (dynamic launcher blur off)"
ui_print "- VehicleMovement support_auto=true (support_color untouched)"
ui_print "- Monster Mode / Boost Mode section enabled (${MODE_NAME} branding)"
ui_print "- immersive.v2 + HiBoard upslide enabled; upslide realblur off"
ui_print "- windowdeformblur=0; realtimeblur / vglasseffect / motionblur stripped"
ui_print "- post-mount.sh will refresh the configstore HAL before zygote on boot"
ui_print "- KernelSU Action button (action.sh) shows live overlay/props/HAL status"
ui_print "- Reboot (or a soft reboot that re-runs post-mount) to apply."
