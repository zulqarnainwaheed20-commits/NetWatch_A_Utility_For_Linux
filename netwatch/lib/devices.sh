# lib/devices.sh - known-device storage and checking
# Sourced by netwatch.sh. Provides: check_devices, list_devices, reset_devices
#
# known.txt format, one device per line:
#   mac|ip|vendor|hostname|first_seen

# Scans once, compares against known devices, alerts on new ones.
check_devices() {
  local first_run=0
  [[ ! -s "$KNOWN_FILE" ]] && first_run=1

  echo "${CYAN}Scanning $SUBNET on $IFACE ...${NC}"

  local found
  found="$(scan_network)"
  if [[ -z "$found" ]]; then
    echo "${YELLOW}No devices found. Check your connection, or try running with sudo.${NC}"
    return
  fi

  local total=0 new=0 mac ip vendor host
  while IFS='|' read -r mac ip vendor; do
    [[ -z "$mac" ]] && continue
    total=$((total + 1))

    # Known device? Match on MAC address (IPs change, MACs mostly don't)
    if grep -qi "^$mac|" "$KNOWN_FILE"; then
      continue
    fi

    host="$(getent hosts "$ip" 2>/dev/null | awk '{print $2; exit}')"
    host="${host:--}"
    echo "$mac|$ip|$vendor|$host|$(date '+%F %T')" >> "$KNOWN_FILE"

    # First run only builds the baseline, no alerts
    (( first_run )) && continue

    new=$((new + 1))
    alert "$mac" "$ip" "$vendor" "$host"
  done <<< "$found"

  if (( first_run )); then
    echo "${GREEN}Baseline saved: $total devices are now trusted.${NC}"
  elif (( new == 0 )); then
    echo "${GREEN}$total devices online, nothing new.${NC}"
  else
    echo "${YELLOW}$total devices online, $new new.${NC}"
  fi
}

# Shows every device seen so far as a table.
list_devices() {
  if [[ ! -s "$KNOWN_FILE" ]]; then
    echo "No devices recorded yet. Run: netwatch.sh scan"
    return
  fi
  { echo "MAC|IP|VENDOR|HOSTNAME|FIRST SEEN"; cat "$KNOWN_FILE"; } | column -t -s '|'
}

# Clears the known-device list so the next scan makes a fresh baseline.
reset_devices() {
  read -r -p "Forget all known devices? [y/N] " answer
  if [[ "$answer" =~ ^[Yy]$ ]]; then
    : > "$KNOWN_FILE"
    echo "${GREEN}Known devices cleared. The next scan will create a new baseline.${NC}"
  else
    echo "Cancelled."
  fi
}