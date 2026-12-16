#!/usr/bin/env bash
# Click on the battery icon: shows percentage + time left as a notification.
BAT=$(find /sys/class/power_supply -maxdepth 1 -iname 'BAT*' 2>/dev/null | head -n1)
[ -z "$BAT" ] && exit 0
cap=$(cat "$BAT/capacity"); st=$(cat "$BAT/status")
t=""
if command -v upower >/dev/null; then
    dev=$(upower -e 2>/dev/null | grep -i BAT | head -n1)
    t=$(upower -i "$dev" 2>/dev/null | awk -F: '/time to (empty|full)/ {gsub(/^ +/,"",$2); print $2; exit}')
fi
notify-send -a Battery "${cap}%" "${st}${t:+ · $t}"
