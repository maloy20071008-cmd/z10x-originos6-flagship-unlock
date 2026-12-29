#!/system/bin/sh
# iQOO Z10x / vivo T4x OriginOS 6 Flagship Unlock - post-mount hook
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
  grep -A4 '^\[vivo\.software\.spacesystem\]$' "$INI" 2>/dev/null
  grep -A3 '^\[vivo\.software\.vehiclemovement\]$' "$INI" 2>/dev/null

  # Only refresh the HAL if the mounted overlay really exposes the unlock.
  if ! awk '
    function trim(s) { sub(/^[ \t\r]+/, "", s); sub(/[ \t\r]+$/, "", s); return s }
    {
      t = trim($0)
      if (t ~ /^\[.*\]$/) { sec = t; next }
      eq = index(t, "=")
      if (!eq) next
      k = trim(substr(t, 1, eq - 1)); v = trim(substr(t, eq + 1))
      if (sec == "[vivo.software.spacesystem]" && k == "version" && v == "3") spver = 1
      if (sec == "[vivo.software.spacesystem]" && k == "level" && v == "1") splvl = 1
      if (sec == "[vivo.software.spacesystem]" && k == "lite" && v == "0") splite = 1
      if (sec == "[vivo.software.vehiclemovement]" && k == "support_auto" && v == "true") vmauto = 1
    }
    END { exit !(spver && splvl && splite && vmauto) }
  ' "$INI"; then
    echo "STATUS: SKIPPED (mounted INI does not contain the unlock; overlay not active)"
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
