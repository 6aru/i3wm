#!/usr/bin/env bash
# volume-mute-toggle.sh — bind to your mute media key.
# Also called when you click the "Mute" action (or left-click, see the
# dunstrc snippet) on the volume notification itself.
set -uo pipefail
DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"

wpctl set-mute @DEFAULT_AUDIO_SINK@ toggle

"${DIR}/volume-notify.sh"
