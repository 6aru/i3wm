#!/usr/bin/env bash
#
# notifications.sh -- dunst notification history in a rofi list.
# Clipboard-style: no search bar, just a scrolling list and key hints.
#
#   C      clear all notifications
#   P      pause notifications (dunst stops popping them up)
#   R      resume notifications
#   Enter  show the selected notification again
#   Esc    close
#
# Requirements: bash, rofi, dunst (dunstctl), jq, python3 (for "12m" ages)
# ---------------------------------------------------------------------------

set -uo pipefail

THEME_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
LIST_THEME="${THEME_DIR}/notifications.rasi"

# Escape text for pango markup (bodies often contain & < >)
pango_escape() {
    sed -e 's/&/\&amp;/g' -e 's/</\&lt;/g' -e 's/>/\&gt;/g'
}

# Collapse newlines/tabs so one notification stays one entry
flatten() {
    tr '\n\t' '  ' | sed -e 's/  */ /g' -e 's/^ //' -e 's/ $//'
}

is_paused() {
    dunstctl is-paused 2>/dev/null | grep -qi true
}

# "12m" style age. dunst timestamps are CLOCK_MONOTONIC microseconds.
now_us() {
    python3 -c 'import time; print(int(time.monotonic() * 1e6))' 2>/dev/null
}

fmt_age() {
    local ts="$1" now="$2" s
    [[ -z "$now" || -z "$ts" || "$ts" -le 0 ]] && return
    s=$(( (now - ts) / 1000000 ))
    (( s < 0 )) && s=0
    if   (( s < 60 ));    then printf 'now'
    elif (( s < 3600 ));  then printf '%dm' $((s / 60))
    elif (( s < 86400 )); then printf '%dh' $((s / 3600))
    else                       printf '%dd' $((s / 86400))
    fi
}

# footer hint: key letter bright, label dim; everything in caps
key() { printf "<span foreground='#cfcfcf'>%s</span> %s" "$1" "$2"; }

BELL_OFF=$'\uf1f6'

while true; do
    paused=false
    is_paused && paused=true
    now=$(now_us)

    # one history entry per line: appname \x1f summary \x1f body \x1f timestamp \x1f id
    mapfile -t rows < <(
        dunstctl history 2>/dev/null \
        | jq -r '.data[0][]?
                 | [ (.appname.data // ""), (.summary.data // ""), (.body.data // ""),
                     ((.timestamp.data // 0) | tostring), ((.id.data // 0) | tostring) ]
                 | map(gsub("[\n\r\t]"; " "))
                 | join("\u001f")' 2>/dev/null
    )

    # paused = whole list dimmed
    if $paused; then app_a='30%'; txt_a='45%'; else app_a='55%'; txt_a='100%'; fi

    entries=()
    ids=()
    extra=()

    if [[ ${#rows[@]} -eq 0 || -z "${rows[0]:-}" ]]; then
        entries+=("<span alpha='55%'>󰂚  no notifications</span>")
        ids+=("")
        # nothing to select: no highlight on the placeholder row
        extra+=(-theme-str 'element selected.normal { background-color: transparent; }')
        if $paused; then
            hint="<span foreground='#ffffff'>${BELL_OFF}  PAUSED</span>   $(key R RESUME)   $(key ESC CLOSE)"
        else
            hint="$(key P PAUSE)   $(key ESC CLOSE)"
        fi
    else
        # newest first
        for ((i = ${#rows[@]} - 1; i >= 0; i--)); do
            IFS=$'\x1f' read -r appname summary body ts id <<< "${rows[$i]}"
            [[ -z "$appname$summary$body" ]] && continue

            app_e=$(printf '%s' "${appname:-unknown}" | flatten | pango_escape)
            txt_e=$(printf '%s' "${summary:-$body}" | flatten | pango_escape)
            age=$(fmt_age "${ts:-0}" "$now")
            head="${app_e}${age:+  ·  ${age}}"

            entries+=("<span size='small' alpha='${app_a}'>${head}</span>"$'\n'"<span alpha='${txt_a}'>${txt_e}</span>")
            ids+=("$id")
        done

        if $paused; then
            hint="<span foreground='#ffffff'>${BELL_OFF}  PAUSED</span>   $(key C CLEAR)   $(key R RESUME)"
        else
            hint="$(key C CLEAR)   $(key P PAUSE)   $(key ESC CLOSE)"
        fi
    fi

    # NUL-separated so each entry can hold two lines
    choice_index=$(printf '%s\0' "${entries[@]}" | rofi -dmenu -format i \
        -sep '\0' \
        -no-sort \
        -markup-rows \
        -theme "$LIST_THEME" \
        "${extra[@]}" \
        -mesg "$hint" \
        -kb-custom-1 "p" \
        -kb-custom-2 "c" \
        -kb-custom-3 "r")
    rc=$?

    # custom keys return an index too (-format i), so check rc first
    case "$rc" in
        10) $paused || dunstctl set-paused true;  continue ;;   # P
        11) dunstctl history-clear 2>/dev/null;   continue ;;   # C
        12) $paused && dunstctl set-paused false; continue ;;   # R
    esac

    [[ $rc -ne 0 || -z "$choice_index" ]] && break

    # Enter: show the selected notification again
    id="${ids[$choice_index]:-}"
    [[ -n "$id" ]] && dunstctl history-pop "$id" 2>/dev/null
    break
done
