#!/usr/bin/env bash
# install.sh - install netwatch system-wide (Kali / Debian / Ubuntu)
# Usage: sudo ./install.sh

set -eu

INSTALL_DIR="/opt/netwatch"
LINK="/usr/local/bin/netwatch"
SRC_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"

if [[ $EUID -ne 0 ]]; then
  echo "Please run as root: sudo ./install.sh"
  exit 1
fi

# Make sure all project files are present
for f in netwatch.sh lib/scan.sh lib/alerts.sh lib/devices.sh; do
  if [[ ! -f "$SRC_DIR/$f" ]]; then
    echo "[-] Missing file: $f"
    exit 1
  fi
done

echo "[*] Installing to $INSTALL_DIR"
mkdir -p "$INSTALL_DIR/lib"
cp "$SRC_DIR/netwatch.sh" "$INSTALL_DIR/"
cp "$SRC_DIR"/lib/*.sh "$INSTALL_DIR/lib/"

# Remove Windows line endings in case the files were edited on Windows
sed -i 's/\r$//' "$INSTALL_DIR/netwatch.sh" "$INSTALL_DIR"/lib/*.sh

chmod 755 "$INSTALL_DIR/netwatch.sh"
chmod 644 "$INSTALL_DIR"/lib/*.sh

echo "[*] Linking $LINK"
ln -sf "$INSTALL_DIR/netwatch.sh" "$LINK"

# Optional dependency: arp-scan gives the best results (vendor names)
if ! command -v arp-scan >/dev/null 2>&1; then
  if command -v apt-get >/dev/null 2>&1; then
    read -r -p "[?] arp-scan is not installed. Install it now? [Y/n] " answer
    if [[ ! "$answer" =~ ^[Nn]$ ]]; then
      apt-get update -qq && apt-get install -y arp-scan
    fi
  else
    echo "[!] arp-scan not found. Install it with your package manager for best results."
  fi
fi

echo
echo "[+] Done. Run it with:  netwatch scan"
echo "    (Run as your normal user, not with sudo, so your data stays in your home folder.)"