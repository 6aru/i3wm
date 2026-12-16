#!/usr/bin/env bash
#
# volume-notify.sh -- volume popup: speaker glyph + value, slim track below.
# No click actions. Not bound to a key directly: volume-up/down/mute-toggle
# call it after changing the volume.
#
# Requirements: wpctl (pipewire), dunst (dunstify)

set -uo pipefail

raw=$(wpctl get-volume @DEFAULT_AUDIO_SINK@ 2>/dev/null)
PERCENT=$(printf '%s' "$raw" | grep -oP '\d+\.\d+' | awk '{printf "%d", $1 * 100}')
[[ -z "$PERCENT" ]] && PERCENT=0

if printf '%s' "$raw" | grep -q MUTED || (( PERCENT == 0 )); then
    GLYPH=$'\uf026'          # speaker, crossed
    BODY="muted"
    VALUE=0
elif (( PERCENT < 50 )); then
    GLYPH=$'\uf027'          # speaker, low
    BODY="$PERCENT"
    VALUE=$PERCENT
else
    GLYPH=$'\uf028'          # speaker, high
    BODY="$PERCENT"
    VALUE=$PERCENT
fi

dunstify \
    -a "Volume" \
    -h "string:x-dunst-stack-tag:volume" \
    -h "int:value:${VALUE}" \
    -u low \
    "$GLYPH" "$BODY"
