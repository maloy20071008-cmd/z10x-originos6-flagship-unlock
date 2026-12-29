#!/system/bin/sh
# iQOO Z10x (Global/CN) / vivo T4x 5G OriginOS 6 Flagship Unlock - post-mount hook (v2.1.0)
# Runs after KernelSU / Hybrid Mount has mounted the module's /vendor/etc/vivo_config.ini
# and before zygote / system_server / SystemUI start.
#
# On a clean cold boot the configstore HAL may not be running yet; it will then start
# later with the mounted INI. On a soft reboot (or any boot where it is already up)
# the old INI is cached in RAM, so we SIGTERM the HAL and let init respawn it. Its .rc
# runs `onrestart setprop vendor.vivoconfigstore.ready false` and the service flips the
# prop back to true after loading the new config.

MODDIR="${0%/*}"
LOGFILE="$MODDIR/post-mount.log"
SERVICE_BIN="vendor.vivo.hardware.configstore@1.0-service"
INI="/vendor/etc/vivo_config.ini"

{
  echo "=== post-mount.sh start ($(date '+%F %T')) ==="
  ls -laZ "$INI" 2>&1
  echo "script_view_sha256: $(sha256sum "$INI" 2>/dev/null)"
  grep -A5 '^\[vivo\.software\.spacesystem\]$' "$INI" 2>/dev/null
  grep -A3 '^\[vivo\.software\.vehiclemovement\]$' "$INI" 2>/dev/null

  # Only refresh the HAL if the mounted overlay exposes the optimized v2 unlock.
  # This also rejects stock INI (no SpaceSystem) and legacy Base/Plus overlays
  # (legacy Plus has realtimeblur/vglasseffect/motionblur/windowdeformblur=1).
  if ! awk '
    function trim(s) { sub(/^[ \t\r]+/, "", s); sub(/[ \t\r]+$/, "", s); return s }
    {
      t = trim($0)
      if (t ~ /^\[.*\]$/) {
        sec = t
        if (sec == "[vivo.software.monstermode]")          has_mm = 1
        if (sec == "[vivo.software.upslide.back.hiboard]") has_ub = 1
        if (sec == "[vivo.software.immersive.v2]")         has_im = 1
        if (sec == "[vivo.software.windowdeformblur]")     has_wd = 1
        if (sec == "[vivo.software.smartkeybacktap]")      has_sk = 1
        if (sec == "[vivo.software.realtimeblur]")         has_rt = 1
        if (sec == "[vivo.software.vglasseffect]")         has_vg = 1
        if (sec == "[vivo.software.motionblur]")           has_mb = 1
        next
      }
      eq = index(t, "=")
      if (!eq) next
      k = trim(substr(t, 1, eq - 1)); v = trim(substr(t, eq + 1))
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
      ok = spver && splvl && splite && spnolb && vmauto && wdzero && imsup && ubreal && has_mm && has_ub && has_im && has_wd && !has_sk && !has_rt && !has_vg && !has_mb
      exit !ok
    }
  ' "$INI"; then
    echo "STATUS: SKIPPED (mounted INI does not contain the optimized v2 unlock; overlay not active)"
    echo "=== post-mount.sh done ==="
    exit 0
  fi

  OLD_PIDS="$(pidof "$SERVICE_BIN" 2>/dev/null)"
  echo "old_configstore_pid: ${OLD_PIDS:-none}"

  if [ -z "$OLD_PIDS" ]; then
    echo "STATUS: NOT_RUNNING_YET (will start cleanly on boot with mounted INI)"
    echo "=== post-mount.sh done ==="
    exit 0
  fi

  for p in $OLD_PIDS; do
    kill -TERM "$p" 2>/dev/null
    echo "kill_term_rc($p): $?"
  done

  RELOADED=0
  NEW_PID=""
  CUR_PIDS=""
  READY=""
  i=0
  while [ "$i" -lt 50 ]; do
    CUR_PIDS="$(pidof "$SERVICE_BIN" 2>/dev/null)"
    READY="$(getprop vendor.vivoconfigstore.ready 2>/dev/null)"
    NEW_PID=""
    for p in $CUR_PIDS; do
      case " $OLD_PIDS " in
        *" $p "*) ;;
        *) NEW_PID="$p" ;;
      esac
    done
    if [ -n "$NEW_PID" ] && [ "$READY" = "true" ]; then
      RELOADED=1
      echo "STATUS: RELOADED_OK new_pid=$NEW_PID ready=$READY elapsed_ms=$((i * 100))"
      break
    fi
    sleep 0.1
    i=$((i + 1))
  done

  if [ "$RELOADED" -ne 1 ]; then
    echo "STATUS: TIMEOUT_OR_FAILED old_pid=$OLD_PIDS cur_pid=${CUR_PIDS:-none} ready=${READY:-unknown}"
  else
    echo "daemon_root_sha256: $(sha256sum "/proc/$NEW_PID/root/vendor/etc/vivo_config.ini" 2>/dev/null)"
  fi

  ps -A -o PID,UID,STIME,NAME 2>/dev/null | grep -i configstore
  echo "=== post-mount.sh done ==="
} > "$LOGFILE" 2>&1
