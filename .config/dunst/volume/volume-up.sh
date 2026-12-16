#!/usr/bin/env bash
# volume-up.sh — bind to your volume-up media key
set -uo pipefail
DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"

# -l 1.0 caps the boost at 100% so you can't over-amplify into distortion;
# drop the -l 1.0 if you want to allow boosting past 100%
wpctl set-volume -l 1.0 @DEFAULT_AUDIO_SINK@ 5%+

"${DIR}/volume-notify.sh"
