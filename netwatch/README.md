# netwatch

A simple bash tool that watches your local network and alerts you when a new device joins.

It scans your LAN, remembers every device it has seen, and flags anything it doesn't recognize. It is useful for spotting unknown devices on your home Wi-Fi.

> **Legal notice:** only scan networks you own or have explicit permission to test.

## Features

- Detects devices with `arp-scan`, `nmap`, or a plain ping sweep (uses whichever is installed)
- Saves a baseline of trusted devices on the first scan
- Alerts on new devices: terminal message, log file, desktop notification
- Shows IP, MAC address, vendor, hostname, and first-seen time
- Watch mode for continuous monitoring
- Pure bash, no heavy dependencies

## Requirements

- Linux (tested on Kali). On Windows, use WSL.
- `ip` command (from `iproute2`, installed by default on most distros)
- Optional but recommended: `arp-scan` (gives vendor names) or `nmap`

## Installation

```bash
git clone "path to git"
cd netwatch
chmod +x install.sh
sudo ./install.sh
```

Or run it without installing:

```bash
chmod +x netwatch.sh
./netwatch.sh scan
```

## Usage

```bash
netwatch scan      # scan once (first run saves a baseline)
netwatch watch     # scan repeatedly, alert on new devices
netwatch list      # show all devices seen so far
netwatch reset     # forget all known devices
netwatch help      # show help
```

Options