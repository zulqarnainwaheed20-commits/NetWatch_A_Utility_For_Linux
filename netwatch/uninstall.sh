#!/usr/bin/env bash
# uninstall.sh - remove netwatch from the system
# Usage: sudo ./uninstall.sh

set -u

INSTALL_DIR="/opt/netwatch"
LINK="/usr/local/bin/netwatch"

if [[ $EUID -ne 0 ]]; then
  echo "Please run as root: sudo ./uninstall.sh"
  exit 1
fi

if [[ ! -d "$INSTALL_DIR" && ! -L "$LINK" ]]; then
  echo "[-] netwatch does not seem to be installed."
  exit 1
fi

echo "[*] Removing $LINK"
rm -f "$LINK"

echo "[*] Removing $INSTALL_DIR"
rm -rf "$INSTALL_DIR"

# User data (known devices and log) lives in each user's home folder.
# Ask before deleting it, since it holds your trusted-device baseline.
# When run with sudo, find the real user's home, not root's.
REAL_USER="${SUDO_USER:-root}"
USER_HOME="$(getent passwd "$REAL_USER" | cut -d: -f6)"
DATA_DIR="$USER_HOME/.netwatch"

if [[ -d "$DATA_DIR" ]]; then
  read -r -p "[?] Also delete your saved data in $DATA_DIR? [y/N] " answer
  if [[ "$answer" =~ ^[Yy]$ ]]; then
    rm -rf "$DATA_DIR"
    echo "[*] Removed $DATA_DIR"
  else
    echo "[*] Kept $DATA_DIR"
  fi
fi

echo "[+] netwatch has been uninstalled."
echo "    (arp-scan was left installed. Remove it with: sudo apt remove arp-scan)"