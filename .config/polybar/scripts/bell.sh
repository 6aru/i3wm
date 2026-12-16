#!/usr/bin/env bash
# Notification bell (dunst).
#   bell + tiny dot  -> history has notifications
#   outline bell     -> nothing waiting
#   crossed bell     -> Do Not Disturb is on
bell=$'\uf0f3'; bell_o=$'\uf0a2'; slash=$'\uf1f6'

if [ "$(dunstctl is-paused 2>/dev/null)" = "true" ]; then
    echo "%{F#777777}${slash}%{F-}"
    exit 0
fi
n=$(dunstctl count history 2>/dev/null || echo 0)
if [ "${n:-0}" -gt 0 ]; then
    echo "${bell}%{T3}●%{T-}"
else
    echo "%{F#777777}${bell_o}%{F-}"
fi
