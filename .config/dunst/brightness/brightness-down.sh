#!/usr/bin/env bash
# brightness-down.sh — bind to your brightness-down media key
set -uo pipefail
DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"

brightnessctl set 5%-

"${DIR}/brightness-notify.sh"
