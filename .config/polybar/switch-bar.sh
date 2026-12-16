#!/usr/bin/env bash
# $mod+F12 -> pin the dock open / back to auto-hide.
PIN=/tmp/polybar-dock.pinned
if [ -e "$PIN" ]; then
    rm -f "$PIN"; msg="Dock: auto-hide"
else
    touch "$PIN"; msg="Dock: pinned open"
fi
command -v notify-send >/dev/null && notify-send -a Polybar "$msg"
