#!/usr/bin/env bash
#
# clipboard.sh — browse clipboard history via cliphist, filter by typing,
# copy the selected entry back to the clipboard, or delete it.
#
#   type       → filters the list (rofi's built-in dmenu search)
#   Enter      → copies the highlighted entry to the clipboard, closes
#   Alt+d      → deletes the highlighted entry, list refreshes in place
#   Esc        → close, no changes
#
# Requirements: bash, rofi, cliphist, wl-clipboard
#
# FIX: the delete key used to be bare "d" (-kb-custom-1 "d"), which
# meant typing the letter "d" while searching deleted whatever was
# highlighted instead of filtering — same bug class as music.sh and
# notifications.sh. Now Alt+d, so typing to search is safe.

set -uo pipefail

THEME_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
LIST_THEME="${THEME_DIR}/clipboard.rasi"
EMPTY_THEME="${THEME_DIR}/clipboard-empty.rasi"

HINT="↵ copy   ⌥+d delete   esc close"

show_empty() {
    rofi -theme "$EMPTY_THEME" -e " CLIPBOARD IS EMPTY "
}

while true; do
    mapfile -t RAW_LINES < <(clipcatctl list 2>/dev/null)

    if [[ ${#RAW_LINES[@]} -eq 0 ]]; then
        show_empty
        exit 0
    fi

    menu_input=$(printf '%s\n' "${RAW_LINES[@]}" | sed 's/^[^:]*:[[:space:]]*//')

    choice_index=$(printf '%s' "$menu_input" | rofi -dmenu -format i \
        -theme "$LIST_THEME" \
        -mesg "$HINT" \
        -kb-custom-1 "Alt+d" \
        -p "search clipboard")
    rc=$?

    if [[ $rc -eq 1 || -z "$choice_index" ]]; then
        break
    fi

    selected_line="${RAW_LINES[$choice_index]}"

    if [[ $rc -eq 10 ]]; then
        # Alt+d — delete this entry, refresh list in place
        clipcatctl remove "${selected_line%%:*}"
        continue
    else
        # Enter — copy this entry back to the clipboard, close
        clipcatctl promote "${selected_line%%:*}"
        break
    fi
done
