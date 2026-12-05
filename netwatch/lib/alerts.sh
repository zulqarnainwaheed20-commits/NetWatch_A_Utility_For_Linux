# lib/alerts.sh - what happens when a new device shows up
# Sourced by netwatch.sh. Provides: alert

# Usage: alert <mac> <ip> <vendor> <hostname>
alert() {
  local mac="$1" ip="$2" vendor="$3" host="$4"

  # 1. Terminal message
  echo "${RED}[!] NEW DEVICE${NC}  $ip  $mac  $vendor  ($host)"

  # 2. Log file
  echo "$(date '+%F %T') NEW $mac $ip $vendor $host" >> "$LOG_FILE"

  # 3. Desktop notification (if available, e.g. on Kali with a desktop)
  if command -v notify-send >/dev/null 2>&1; then
    notify-send "netwatch: new device" "$ip ($vendor)" 2>/dev/null
  fi

  # 4. Terminal bell
  printf '\a'
}