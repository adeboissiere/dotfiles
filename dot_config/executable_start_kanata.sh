#!/bin/bash
set -euo pipefail

KANATA="/opt/homebrew/bin/kanata"
CONFIG="/Users/alban/.config/kanata.kbd"
VIRTUAL_HID_MANAGER="/Applications/.Karabiner-VirtualHIDDevice-Manager.app/Contents/MacOS/Karabiner-VirtualHIDDevice-Manager"
DAEMON_PATH="/Library/Application Support/org.pqrs/Karabiner-DriverKit-VirtualHIDDevice/Applications/Karabiner-VirtualHIDDevice-Daemon.app/Contents/MacOS/Karabiner-VirtualHIDDevice-Daemon"
DAEMON_LOG="/tmp/karabiner-virtualhid-daemon.log"
MANAGER_LOG="/tmp/karabiner-virtualhid-manager.log"

if pgrep -f "kanata .*--cfg ${CONFIG}" > /dev/null; then
    echo "Kanata is already running."
    exit 0
fi

# --- Step 1: Activate Karabiner VirtualHIDDevice ---
echo "Activating Karabiner VirtualHIDDevice..."
sudo "$VIRTUAL_HID_MANAGER" activate > "$MANAGER_LOG" 2>&1

# --- Step 2: Start the daemon if not already running ---
# Check if daemon is running
if pgrep -f "^${DAEMON_PATH}$" > /dev/null; then
    echo "Karabiner daemon is already running."
else
    echo "Starting Karabiner daemon..."
    sudo /bin/sh -c 'nohup "$1" > "$2" 2>&1 &' sh "$DAEMON_PATH" "$DAEMON_LOG"
    sleep 1  # Give it a moment to start
fi

# --- Step 3: Start kanata with config ---
echo "Starting kanata..."
sudo "$KANATA" --no-wait --cfg "$CONFIG"

echo "All done!"
