# lib/scan.sh - network detection and scanning
# Sourced by netwatch.sh. Provides: detect_network, scan_network

SUBNET=""

# Finds the interface and subnet to scan. Sets IFACE and SUBNET.
detect_network() {
  if [[ -z "$IFACE" ]]; then
    IFACE="$(ip route 2>/dev/null | awk '/^default/ {print $5; exit}')"
  fi
  if [[ -z "$IFACE" ]]; then
    echo "${RED}No active network interface found. Are you connected?${NC}" >&2
    exit 1
  fi

  SUBNET="$(ip -o -f inet addr show "$IFACE" 2>/dev/null | awk '{print $4; exit}')"
  if [[ -z "$SUBNET" ]]; then
    echo "${RED}No IPv4 address found on interface $IFACE.${NC}" >&2
    exit 1
  fi
}

# Prints one line per device found: mac|ip|vendor
# Uses arp-scan if installed, else nmap, else ping sweep + ARP table.
scan_network() {
  if command -v arp-scan >/dev/null 2>&1; then
    $SUDO arp-scan --localnet --interface "$IFACE" 2>/dev/null |
      awk -F'\t' '$1 ~ /^[0-9]+\.[0-9]+\.[0-9]+\.[0-9]+$/ {print tolower($2) "|" $1 "|" $3}'

  elif command -v nmap >/dev/null 2>&1; then
    $SUDO nmap -sn -n "$SUBNET" 2>/dev/null | awk '
      /^Nmap scan report/ {ip=$NF}
      /^MAC Address:/ {
        mac=tolower($3); v=$0
        sub(/^MAC Address: [^ ]+ \(/, "", v)
        sub(/\)$/, "", v)
        print mac "|" ip "|" v
      }'

  else
    # Fallback: ping every address in the /24, then read the ARP table
    local base="${SUBNET%.*}" i
    for i in $(seq 1 254); do
      ping -c1 -W1 "$base.$i" >/dev/null 2>&1 &
    done
    wait
    ip neigh show dev "$IFACE" |
      awk '$2=="lladdr" && $NF!="FAILED" {print tolower($3) "|" $1 "|Unknown"}'
  fi | sort -u
}