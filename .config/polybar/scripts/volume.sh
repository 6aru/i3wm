#!/usr/bin/env bash
# Volume icon, icon only. Muted = dim crossed speaker. Updates instantly.
up=$'\uf028'; down=$'\uf027'; off=$'\uf026'

print_state() {
    local line vol
    line=$(wpctl get-volume @DEFAULT_AUDIO_SINK@ 2>/dev/null) || { echo ""; return; }
    vol=$(awk '{printf "%d", $2*100}' <<<"$line")
    if grep -q MUTED <<<"$line"; then
        echo "%{F#555555}${off}%{F-}"
    elif [ "${vol:-0}" -ge 50 ]; then
        echo "$up"
    else
        echo "$down"
    fi
}

trap 'pkill -P $$ 2>/dev/null' EXIT TERM INT
print_state
pactl subscribe 2>/dev/null | grep --line-buffered "sink" | while read -r _; do print_state; done
