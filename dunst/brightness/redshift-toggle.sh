#!/usr/bin/env bash
#
# redshift-toggle.sh — turns redshift's color-temperature shift on/off.
# Called when you click the "Redshift" action (or left-click, see the
# dunstrc snippet) on the brightness notification.
#
# "On" here means starting redshift as a background process using its
# default config (~/.config/redshift/redshift.conf or /etc/redshift.conf —
# see `man redshift` for location/temperature settings). "Off" kills it
# and resets the screen to normal color temperature.

set -uo pipefail

if pgrep -x redshift >/dev/null; then
    pkill -x redshift
    redshift -x   # reset color temperature back to normal
else
    redshift &
    disown
fi
