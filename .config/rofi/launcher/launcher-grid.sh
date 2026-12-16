#!/usr/bin/env bash
# launcher-grid.sh — icon-only grid launcher, search bar always visible
set -uo pipefail
DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"

rofi -show drun -theme "${DIR}/launcher-grid.rasi" -p ""
