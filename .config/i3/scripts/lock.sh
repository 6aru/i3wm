#!/usr/bin/env bash
#
# lock.sh — avatar + ring in the top-left corner, clock centered on
# screen independently of the indicator.
#
# i3lock-color has no separate "avatar badge" element — its only image
# option sets the whole background. So this script:
#   1. builds a plain black background image the size of your screen
#   2. composites a circular-cropped copy of your avatar onto its
#      top-left corner
#   3. runs i3lock-color with --indpos pointing at that same corner, so
#      the password ring lines up around the avatar, while --time-pos /
#      --date-pos use screen-center expressions to keep the clock in the
#      middle regardless of where the indicator sits
#
# Requirements: i3lock-color, ImageMagick (`convert`), xrandr

set -uo pipefail

AVATAR_PATH="${AVATAR_PATH:-$HOME/.config/i3/scripts/gitp.jpg}"
USERNAME="${USER:-$(whoami)}"

AVATAR_SIZE=88     # diameter of the avatar circle, in px
MARGIN=30          # distance from the screen's top-left corner, in px
RADIUS=52          # ring radius — a bit larger than the avatar so it
                   # visibly surrounds it rather than overlapping it
RING_WIDTH=3

BG="/tmp/i3lock-bg.png"
AVATAR_ROUND="/tmp/i3lock-avatar-round.png"

# --- detect resolution of the primary/first active display ---------------
# NOTE: this grabs the FIRST active output from xrandr. On a multi-monitor
# setup this generates a background sized for only one screen — see
# README for what to do if you run more than one display.
RES=$(xrandr --current | grep '\*' | head -1 | awk '{print $1}')
W="${RES%x*}"
H="${RES#*x}"

if [[ -z "$W" || -z "$H" ]]; then
    echo "Couldn't detect screen resolution via xrandr — falling back to 1920x1080" >&2
    W=1920
    H=1080
fi

# --- build the background image -------------------------------------------
convert -size "${W}x${H}" xc:'#000000' "$BG"

if [[ -f "$AVATAR_PATH" ]]; then
    # crop the avatar to a square, then mask it into a circle
    convert "$AVATAR_PATH" \
        -resize "${AVATAR_SIZE}x${AVATAR_SIZE}^" \
        -gravity center -extent "${AVATAR_SIZE}x${AVATAR_SIZE}" \
        \( +clone -alpha extract \
           -fill black -colorize 100% \
           -fill white -draw "circle $((AVATAR_SIZE / 2)),$((AVATAR_SIZE / 2)) $((AVATAR_SIZE / 2)),0" \) \
        -alpha off -compose CopyOpacity -composite "$AVATAR_ROUND"

    convert "$BG" "$AVATAR_ROUND" -geometry "+${MARGIN}+${MARGIN}" -composite "$BG"
else
    echo "No avatar found at ${AVATAR_PATH} — locking with just the ring, no image" >&2
fi

# center of the avatar circle — this is what --indpos targets
IND_X=$(( MARGIN + AVATAR_SIZE / 2 ))
IND_Y=$(( MARGIN + AVATAR_SIZE / 2 ))

# --- lock ------------------------------------------------------------------
i3lock \
    --image="$BG" \
    --inside-color=00000000 \
    --ring-color=ffffff33 \
    --ringver-color=ffffff66 \
    --ringwrong-color=ff5c5c99 \
    --keyhl-color=ffffff88 \
    --bshl-color=ffffff44 \
    --separator-color=00000000 \
    --indicator \
    --ind-pos="${IND_X}:${IND_Y}" \
    --radius=${RADIUS} \
    --ring-width=${RING_WIDTH} \
    --greeter-text="$USERNAME" \
    --greeter-pos="ix:iy+70" \
    --greeter-color=ffffff66 \
    --greeter-size=11 \
    --clock \
    --time-str="%H:%M" \
    --time-font="JetBrainsMono Nerd Font:bold" \
    --time-size=220 \
    --time-align=0 \
    --time-color=ffffffdd \
    --time-pos="w/2:h/2+20" \
    --date-str="$(date +'%A, %B %e' | tr a-z A-Z)" \
    --date-font="JetBrainsMono Nerd Font:bold" \
    --date-size=28 \
    --date-align=0 \
    --date-color=ffffff66 \
    --date-pos="w/2:h/2+105"

rm -f "$BG" "$AVATAR_ROUND"
