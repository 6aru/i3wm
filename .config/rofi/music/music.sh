#!/usr/bin/env bash
#
#   Enter          → play the highlighted source, pause all others
#   Alt+p          → toggle play/pause on the highlighted source only
#   Esc            → close, no changes

set -uo pipefail

SEP=$'\x1f'

THEME_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
LIST_THEME="${THEME_DIR}/music.rasi"
EMPTY_THEME="${THEME_DIR}/music-empty.rasi"

FG="#ffffffe6"
FG_MUTED="#ffffff8a"
HINT="↑↓ select · enter play · ⌥+p pause · esc close"

pango_escape() {
    sed -e 's/&/\&amp;/g' -e 's/</\&lt;/g' -e 's/>/\&gt;/g'
}

# seconds (float or int) -> "M:SS"
fmt_time() {
    local total_sec=${1%.*}   # drop any decimal part
    [[ -z "$total_sec" || ! "$total_sec" =~ ^[0-9]+$ ]] && total_sec=0
    printf '%d:%02d' $(( total_sec / 60 )) $(( total_sec % 60 ))
}

source_label() {
    case "$1" in
        *spotify*)                        echo "spotify" ;;
        *firefox*|*chrom*|*brave*|*edge*) echo "browser" ;;
        *mpd*)                            echo "mpd" ;;
        *)                                echo "$1" ;;
    esac
}

show_nothing_playing() {
    rofi -theme "$EMPTY_THEME" -e "nothing playing right now"
}

while true; do
    mapfile -t PLAYERS < <(playerctl -l 2>/dev/null || true)

    if [[ ${#PLAYERS[@]} -eq 0 ]]; then
        show_nothing_playing
        exit 0
    fi

    entries=()
    for p in "${PLAYERS[@]}"; do
        title=$(playerctl -p "$p" metadata title 2>/dev/null); [[ -z "$title" ]] && title="Unknown title"
        artist=$(playerctl -p "$p" metadata artist 2>/dev/null); [[ -z "$artist" ]] && artist="Unknown artist"
        pos=$(playerctl -p "$p" position 2>/dev/null || echo 0)
        length_us=$(playerctl -p "$p" metadata mpris:length 2>/dev/null || echo 0)
        [[ "$length_us" =~ ^[0-9]+$ ]] || length_us=0
        length_sec=$(( length_us / 1000000 ))

        label=$(source_label "$p")
        pos_fmt=$(fmt_time "$pos")
        len_fmt=$(fmt_time "$length_sec")

        title_e=$(printf '%s' "$title" | pango_escape)
        artist_e=$(printf '%s' "$artist" | pango_escape)

        entries+=("$(printf '<span color="%s"><b>%s</b></span><span color="%s"> · %s · %s · %s/%s</span>' \
            "$FG" "$title_e" \
            "$FG_MUTED" "$artist_e" "$label" "$pos_fmt" "$len_fmt")")
    done

    menu_input=""
    for e in "${entries[@]}"; do
        menu_input+="${e}${SEP}"
    done

    choice_index=$(printf '%s' "$menu_input" | rofi -dmenu -sep "$SEP" -format i \
        -no-sort \
        -markup-rows \
        -theme "$LIST_THEME" \
        -mesg "$HINT" \
        -kb-custom-1 "Alt+p" \
        -p "now playing")
    rc=$?

    if [[ $rc -eq 1 || -z "$choice_index" ]]; then
        break
    fi

    selected="${PLAYERS[$choice_index]}"

    if [[ $rc -eq 10 ]]; then
        playerctl -p "$selected" play-pause 2>/dev/null
        continue
    else
        for p in "${PLAYERS[@]}"; do
            [[ "$p" != "$selected" ]] && playerctl -p "$p" pause 2>/dev/null
        done
        playerctl -p "$selected" play 2>/dev/null
        break
    fi
done
