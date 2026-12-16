#!/usr/bin/env bash
# Workspaces 1..N, always visible (even empty ones). Click = switch,
# scroll = prev/next. Focused = lit tile + underline, used = normal,
# empty = dim, urgent = inverted. Needs: i3, jq.
COUNT=${1:-5}

render() {
    local json states n s out=""
    json=$(i3-msg -t get_workspaces 2>/dev/null) || return
    states=$(jq -r --argjson c "$COUNT" '
        [range(1; $c+1) as $n
         | (map(select(.num == $n)) | if length == 0 then "e"
            elif .[0].urgent then "u"
            elif .[0].focused then "f"
            else "o" end)] | join(" ")' <<<"$json")
    n=0
    for s in $states; do
        n=$((n+1))
        case "$s" in
            f) out+="%{A1:i3-msg workspace number $n:}%{T2}%{B#2e2e2e}%{u#ffffff}%{+u} $n %{-u}%{B-}%{T-}%{A}" ;;
            u) out+="%{A1:i3-msg workspace number $n:}%{T2}%{R} $n %{R}%{T-}%{A}" ;;
            o) out+="%{A1:i3-msg workspace number $n:}%{F#c8c8c8} $n %{F-}%{A}" ;;
            *) out+="%{A1:i3-msg workspace number $n:}%{F#4a4a4a} $n %{F-}%{A}" ;;
        esac
    done
    echo "%{A4:i3-msg workspace prev:}%{A5:i3-msg workspace next:}${out}%{A}%{A}"
}

trap 'pkill -P $$ 2>/dev/null' EXIT TERM INT
render
i3-msg -t subscribe -m '["workspace"]' | while read -r _; do render; done
