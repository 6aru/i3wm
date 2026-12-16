#!/usr/bin/env bash
# Monochrome battery icon. Charging = bolt first. <=15% and not charging
# = inverted (white tile) so it's impossible to miss. No battery = empty.
BAT=$(find /sys/class/power_supply -maxdepth 1 -iname 'BAT*' 2>/dev/null | head -n1)
[ -z "$BAT" ] && exit 0
cap=$(cat "$BAT/capacity" 2>/dev/null); st=$(cat "$BAT/status" 2>/dev/null)
[ -z "$cap" ] && exit 0

if   [ "$cap" -gt 87 ]; then ic=$'\uf240'
elif [ "$cap" -gt 62 ]; then ic=$'\uf241'
elif [ "$cap" -gt 37 ]; then ic=$'\uf242'
elif [ "$cap" -gt 12 ]; then ic=$'\uf243'
else ic=$'\uf244'; fi

bolt=""; [ "$st" = "Charging" ] && bolt=$'\uf0e7'
if [ "$cap" -le 15 ] && [ "$st" != "Charging" ] && [ "$st" != "Full" ]; then
    echo "%{R} ${ic} %{R}"
else
    echo "${bolt}${ic}"
fi
