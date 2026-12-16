#!/usr/bin/env bash
# Shows the dock when the mouse touches the bottom edge (centre band),
# hides it ~0.4s after the mouse leaves. Needs: xdotool, polybar >= 3.5.
#
# Tweak these if you change the dock size in config.ini.
DOCK_W=${DOCK_W:-400}      # must match [bar/dock] width
DOCK_H=36                  # must match [bar/dock] height
DOCK_GAP=8                 # must match [bar/dock] offset-y
TRIGGER_W=${TRIGGER_W:-600} # width of the bottom-edge hover zone (centred)
EDGE=2                     # px from the bottom that count as "touching"
POLL=0.1                   # seconds between mouse checks
GRACE=4                    # polls outside the dock before hiding

PIDFILE=/tmp/polybar-dock.pid
PIN=/tmp/polybar-dock.pinned

dock() { local pid; pid=$(cat "$PIDFILE" 2>/dev/null) || return
         polybar-msg -p "$pid" cmd "$1" >/dev/null 2>&1; }

# The bars are override-redirect windows, so the window manager never
# stacks them: windows opened later would cover them. Raise them ourselves.
raise() { xdotool search --name "$1" windowraise %@ >/dev/null 2>&1; }

read -r SW SH < <(xdotool getdisplaygeometry)

# the dock starts visible; wait for it, then hide it
sleep 1
dock hide
raise '^polybar-handle'
state=hidden
away=0
tick=0

while true; do
    eval "$(xdotool getmouselocation --shell)"   # sets X, Y

    left=$(( (SW - TRIGGER_W) / 2 )); right=$(( left + TRIGGER_W ))
    at_edge=0
    [ "$Y" -ge $(( SH - EDGE )) ] && [ "$X" -ge "$left" ] && [ "$X" -le "$right" ] && at_edge=1

    dl=$(( (SW - DOCK_W) / 2 - 20 )); dr=$(( dl + DOCK_W + 40 ))
    in_dock=0
    [ "$Y" -ge $(( SH - DOCK_H - DOCK_GAP - 12 )) ] && [ "$X" -ge "$dl" ] && [ "$X" -le "$dr" ] && in_dock=1

    if [ -e "$PIN" ]; then
        [ "$state" = hidden ] && { dock show; sleep 0.05; raise '^polybar-dock'; state=shown; }
        away=0
    elif [ "$state" = hidden ]; then
        [ "$at_edge" = 1 ] && { dock show; sleep 0.05; raise '^polybar-dock'; state=shown; away=0; }
    else
        if [ "$at_edge" = 1 ] || [ "$in_dock" = 1 ]; then
            away=0
        else
            away=$(( away + 1 ))
            [ "$away" -ge "$GRACE" ] && { dock hide; state=hidden; }
        fi
    fi
    # keep the visible bar above newly opened windows (~once a second)
    tick=$(( tick + 1 ))
    if [ "$tick" -ge 10 ]; then
        tick=0
        if [ "$state" = hidden ]; then raise '^polybar-handle'; else raise '^polybar-dock'; fi
    fi
    sleep "$POLL"
done
