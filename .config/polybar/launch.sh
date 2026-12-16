#!/usr/bin/env bash
# Starts the idle handle + the dock + the hover watcher.

# Stop everything from a previous run (bars, tail-mode scripts, watcher)
pkill -f "scripts/dock-autohide.sh" 2>/dev/null
killall -q polybar
pkill -f "scripts/player-icon.sh" 2>/dev/null
pkill -f "scripts/workspaces.sh" 2>/dev/null
pkill -f "scripts/volume.sh" 2>/dev/null
pkill -f "scripts/mute.sh" 2>/dev/null
pkill -f "i3-msg -t subscribe" 2>/dev/null
pkill -f "playerctl status -F" 2>/dev/null

while pgrep -u "$UID" -x polybar >/dev/null; do sleep 0.2; done

CFG="$HOME/.config/polybar/config.ini"
PIDFILE=/tmp/polybar-dock.pid

polybar handle -c "$CFG" >> /tmp/polybar-handle.log 2>&1 &
polybar dock   -c "$CFG" >> /tmp/polybar-dock.log   2>&1 &
echo $! > "$PIDFILE"

# Hover watcher: shows the dock at the bottom edge, hides it on leave
"$HOME/.config/polybar/scripts/dock-autohide.sh" >> /tmp/polybar-autohide.log 2>&1 &

disown -a
echo "Dock launched. Logs: /tmp/polybar-dock.log /tmp/polybar-autohide.log"
