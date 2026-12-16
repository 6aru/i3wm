#!/usr/bin/env bash
# Prints ▶ / ⏸ for whichever MPRIS player is currently active
# (Spotify, VLC, mpv, browser tabs, mpd via mpDris2, etc).
# Runs in polybar tail mode: prints once immediately, then a new
# line every time playback state changes -- no polling needed.

print_icon() {
    case "$1" in
        Playing) echo "󰏤" ;;
        *)       echo "" ;;
    esac
}

print_icon "$(playerctl status 2>/dev/null)"

playerctl status -F 2>/dev/null | while read -r status; do
    print_icon "$status"
done
