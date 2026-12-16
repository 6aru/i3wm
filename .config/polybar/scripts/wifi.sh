#!/usr/bin/env bash
# Uses the two Nerd Font MDI glyphs
#   nf-md-wifi        (f05a9) -- connected, full white
#   nf-md-wifi_cancel  (f16bc) -- disconnected, dimmed via alpha
# Requires a Nerd Font with Material Design Icons (e.g. JetBrainsMono
# Nerd Font) set as one of the bar's font-N entries.

connected_icon=$'\U000f05a9'
disconnected_icon=$'\U000f16bc'

if nmcli -t -f STATE g 2>/dev/null | grep -q "^connected" \
   || iwgetid -r &>/dev/null; then
    echo "%{F#ffffff}${connected_icon}%{F-}"
else
    # 8-digit hex = AARRGGBB: 66 alpha ≈ 40% opacity, white-gray
    echo "%{F#66ffffff}${disconnected_icon}%{F-}"
fi
