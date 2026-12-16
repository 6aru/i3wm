#!/usr/bin/env bash
# volume-down.sh — bind to your volume-down media key
set -uo pipefail
DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"

wpctl set-volume @DEFAULT_AUDIO_SINK@ 5%-

"${DIR}/volume-notify.sh"
