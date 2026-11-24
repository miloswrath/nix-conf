# This file is embedded in writeShellApplication (bash, errexit, nounset, pipefail).
export WINEPREFIX="${RBW_PREFIX:-${XDG_DATA_HOME:-$HOME/.local/share}/rekordbox-wine/prefix}"
export WINESERVER="$RBW_RUNTIME/bin/wineserver"
export WINEDEBUG="${WINEDEBUG:--all}"
export WINEDLLOVERRIDES="winemenubuilder.exe=d"
wine="$RBW_RUNTIME/bin/wine"

usage() {
  echo 'Usage: rekordbox-wine [--setup | --install /path/to/installer.exe | --check | --stop | --url rekordboxdj://...]'
  echo 'RBW_PREFIX=/path selects a different Wine prefix.'
}

find_exe() {
  find "$WINEPREFIX/drive_c/Program Files" -type f -iname rekordbox.exe -print 2>/dev/null | sort -V | tail -n 1
}

# Every process started in this prefix carries WINEPREFIX in its environment,
# including ones that wineserver -k cannot reach (rekordboxAgent's Electron
# helpers, the powershell rekordbox spawns). Match on that, never on names.
prefix_pids() {
  local env pid
  for env in /proc/[0-9]*/environ; do
    pid=${env#/proc/}
    pid=${pid%/environ}
    [[ "$pid" == "$$" || "$pid" == "$BASHPID" ]] && continue
    grep -qzxF -- "WINEPREFIX=$WINEPREFIX" "$env" 2>/dev/null && echo "$pid"
  done
  return 0
}

# Tear down the whole session for this prefix. wineserver -k alone leaves
# clients that are blocked in poll() alive, still holding files and devices.
stop_session() {
  local pids
  "$WINESERVER" -k 2>/dev/null || true
  sleep 1
  pids=$(prefix_pids)
  [[ -n "$pids" ]] || return 0
  # shellcheck disable=SC2086
  kill $pids 2>/dev/null || true
  sleep 1
  pids=$(prefix_pids)
  # shellcheck disable=SC2086
  [[ -z "$pids" ]] || kill -9 $pids 2>/dev/null || true
}

case "${1:-}" in
  --help|-h) usage; exit 0 ;;
  --url)
    # OAuth returns while rekordbox is running. Never reconfigure or terminate
    # the prefix here, and never send the callback to the system Wine prefix.
    [[ $# == 2 && "$2" == rekordboxdj://* ]] || { usage >&2; exit 2; }
    [[ -f "$WINEPREFIX/system.reg" ]] || { echo 'Run --install first.' >&2; exit 1; }
    exec "$wine" start "$2"
    ;;
  --stop)
    [[ $# == 1 ]] || { usage >&2; exit 2; }
    stop_session
    echo "Stopped every process in $WINEPREFIX."
    exit 0
    ;;
  --check)
    "$wine" --version
    failed=0
    [[ -f "$WINEPREFIX/.rekordbox-setup-v1" ]] || { echo 'Prefix setup missing: run --setup.'; failed=1; }
    if exe=$(find_exe) && [[ -n "$exe" ]]; then
      printf 'Installed: %s\n' "$exe"
    else
      echo 'rekordbox is not installed: use --install /path/to/installer.exe.'
      failed=1
    fi
    [[ -r /dev/ntsync && -w /dev/ntsync ]] || { echo '/dev/ntsync is unavailable; rebuild and reboot.'; failed=1; }
    if ! lsusb -d 2b73:0045; then
      echo 'DDJ-FLX4 is not connected.'; failed=1
    fi
    if [[ -n "$(prefix_pids)" ]]; then
      echo 'Processes from a previous session are still running: use --stop.'; failed=1
    fi
    aplay -l
    aconnect -l
    echo 'These checks do not verify Apple Music playback or headphone cue.'
    exit "$failed"
    ;;
  --install)
    [[ $# == 2 && -f "$2" ]] || { usage >&2; exit 2; }
    installer=$(realpath -- "$2")
    ;;
  --setup|"") [[ $# -le 1 ]] || { usage >&2; exit 2; } ;;
  *) usage >&2; exit 2 ;;
esac

mkdir -p "$WINEPREFIX"
# A second launcher must not rewrite settings while a set is running.
# Wine children must never inherit fd 9 (9>&-): a leftover process holding the
# lock blocks every later launch with no visible error from the desktop entry.
exec 9>"$WINEPREFIX/.launcher.lock"
flock -n 9 || { echo 'rekordbox is already running through this launcher.' >&2; exit 1; }

# Holding the lock means no launcher owns this prefix, so anything still
# running in it is left over from a session that did not shut down cleanly.
stop_session
trap 'stop_session' EXIT
trap 'exit 130' INT TERM HUP

if [[ ! -f "$WINEPREFIX/.rekordbox-setup-v1" ]]; then
  "$wine" wineboot -u 9>&-
  "$WINESERVER" -w
  "$wine" reg add 'HKCU\Software\Wine' /v Version /d win10 /f 9>&-
  "$wine" reg add 'HKCU\Software\Wine\Drivers' /v Audio /d alsa /f 9>&-
  "$wine" reg add 'HKCU\Software\Wine\Drivers' /v Graphics /d x11 /f 9>&-
  "$WINESERVER" -w
  touch "$WINEPREFIX/.rekordbox-setup-v1"
fi

python3 "$RBW_AUDIO_SETUP" "$WINEPREFIX"
case "${1:-}" in
  --setup) echo 'Prefix ready. Install rekordbox with --install /path/to/installer.exe.' ;;
  --install)
    # /S installs into the already-configured prefix without starting
    # rekordbox afterwards; the language prompt may still appear once.
    "$wine" "$installer" /S 9>&-
    exe=$(find_exe) || true
    [[ -n "$exe" ]] || { echo 'The installer finished but no rekordbox.exe was found.' >&2; exit 1; }
    printf 'Installed: %s\nStart it with: rekordbox-wine\n' "$exe"
    ;;
  *)
    exe=$(find_exe) || true
    [[ -n "$exe" ]] || { echo 'Install rekordbox first: rekordbox-wine --install /path/to/installer.exe' >&2; exit 1; }
    if [[ "$exe" != *'7.2.18/'* ]]; then
      echo 'Warning: the FLX4 success report used 7.2.18; this installed version is unverified.' >&2
    fi
    cd "$(dirname "$exe")" || exit 1
    # Returns when rekordbox.exe exits; the EXIT trap then stops the agent,
    # powershell and Wine services that would otherwise linger.
    "$wine" "$exe" 9>&- || true
    ;;
esac
