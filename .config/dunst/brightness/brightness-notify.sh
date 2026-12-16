#!/usr/bin/env bash
#
# brightness-notify.sh -- brightness popup: sun glyph + value, slim track
# below. No click actions. Called by brightness-up.sh / brightness-down.sh.
#
# Requirements: brightnessctl, dunst (dunstify)

set -uo pipefail

raw=$(brightnessctl g 2>/dev/null)
max=$(brightnessctl m 2>/dev/null)
if [[ -z "$raw" || -z "$max" || "$max" -eq 0 ]]; then
    PERCENT=0
else
    PERCENT=$(( raw * 100 / max ))
fi

GLYPH=$'\uf185'              # sun

dunstify \
    -a "Brightness" \
    -h "string:x-dunst-stack-tag:brightness" \
    -h "int:value:${PERCENT}" \
    -u low \
    "$GLYPH" "$PERCENT"
