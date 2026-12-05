#!/usr/bin/env bash
# netwatch - watch your LAN for new devices
#
# Main entry point: sets up config, loads lib/*.sh, runs the chosen command.
# Only scan networks you own or have permission to test.

set -u

VERSION="1.0.0"

# --- Locate ourselves (works even when run through a symlink) -------------
SCRIPT_PATH="$(readlink -f "${BASH_SOURCE[0]}")"
SCRIPT_DIR="$(dirname "$SCRIPT_PATH")"
LIB_DIR="$SCRIPT_DIR/lib"

# --- Config (override with environment variables) -------------------------
DATA_DIR="${NETWATCH_DIR:-$HOME/.netwatch}"
KNOWN_FILE="$DATA_DIR/known.txt"   # mac|ip|vendor|hostname|first_seen
LOG_FILE="$DATA_DIR/netwatch.log"
INTERVAL="${INTERVAL:-60}"         # seconds between scans in watch mode
IFACE="${IFACE:-}"                 # empty = auto-detect

# --- Colors (disabled when output is not a terminal) ----------------------
if [[ -t 1 ]]; then
  RED=$'\e[31m'; GREEN=$'\e[32m'; YELLOW=$'\e[33m'; CYAN=$'\e[36m'; NC=$'\e[0m'
else
  RED=""; GREEN=""; YELLOW=""; CYAN=""; NC=""
fi

# --- Root helper: arp-scan and nmap need root to read MAC addresses -------
SUDO=""
[[ $EUID -ne 0 ]] && SUDO="sudo"

# --- Load modules ---------------------------------------------------------
for lib in scan alerts devices; do
  if [[ -f "$LIB_DIR/$lib.sh" ]]; then
    # shellcheck source=/dev/null
    source "$LIB_DIR/$lib.sh"
  else
    echo "${RED}Missing module: $LIB_DIR/$lib.sh${NC}" >&2
    exit 1
  fi
done

usage() {
  cat <<EOF
netwatch $VERSION - watch your LAN for new devices

Usage: netwatch.sh <command>

Commands:
  scan       Scan once. First run saves a baseline; later runs flag new devices
  watch      Scan repeatedly (every ${INTERVAL}s, set with INTERVAL=30)
  list       Show all devices seen so far
  reset      Forget all known devices
  version    Show version
  help       Show this message

Environment:
  IFACE=wlan0        Use a specific network interface
  INTERVAL=30        Seconds between scans in watch mode
  NETWATCH_DIR=path  Where to store data (default: ~/.netwatch)
EOF
}

main() {
  if ! [[ "$INTERVAL" =~ ^[0-9]+$ ]] || (( INTERVAL < 1 )); then
    echo "${RED}INTERVAL must be a whole number of seconds (got: $INTERVAL)${NC}" >&2
    exit 1
  fi

  mkdir -p "$DATA_DIR"
  touch "$KNOWN_FILE" "$LOG_FILE"

  local cmd="${1:-scan}"
  case "$cmd" in
    scan)
      detect_network
      check_devices
      ;;
    watch)
      detect_network
      trap 'echo; echo "Stopped."; exit 0' INT TERM
      echo "Watching every ${INTERVAL}s. Press Ctrl+C to stop."
      while true; do
        check_devices
        sleep "$INTERVAL"
      done
      ;;
    list)
      list_devices
      ;;
    reset)
      reset_devices
      ;;
    version|-v|--version)
      echo "netwatch $VERSION"
      ;;
    help|-h|--help)
      usage
      ;;
    *)
      echo "${RED}Unknown command: $cmd${NC}" >&2
      echo >&2
      usage >&2
      exit 1
      ;;
  esac
}

main "$@"