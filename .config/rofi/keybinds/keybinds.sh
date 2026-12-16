#!/usr/bin/env bash
# I3_CONFIG — path to your i3 config (defaults to ~/.config/i3/config)

set -uo pipefail

I3_CONFIG="${I3_CONFIG:-$HOME/.config/i3/config}"
THEME_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
THEME="${THEME_DIR}/keybinds.rasi"

if [[ ! -f "$I3_CONFIG" ]]; then
    rofi -theme "$THEME" -e "i3 config not found at ${I3_CONFIG}"
    exit 1
fi

# --- friendly key formatting -----------------------------------------------
friendly_key() {
    local k="$1"
    k="${k//\$mod/win}"
    k="${k//\$alt/alt}"
    k="${k//Mod4/win}"
    k="${k//Mod1/alt}"
    k="${k//+/ + }"

    # a few common XF86 media keys get friendlier names; anything else
    # just falls through as-is
    case "$k" in
        *XF86MonBrightnessUp*)   k="brightness up" ;;
        *XF86MonBrightnessDown*) k="brightness down" ;;
        *XF86AudioRaiseVolume*)  k="volume up" ;;
        *XF86AudioLowerVolume*)  k="volume down" ;;
        *XF86AudioMute*)         k="mute" ;;
        *XF86AudioNext*)         k="next track" ;;
        *XF86AudioPrev*)         k="previous track" ;;
        *XF86AudioPlay*)         k="play / pause" ;;
        *XF86AudioStop*)         k="stop" ;;
    esac

    echo "$k" | tr '[:upper:]' '[:lower:]'
}

# --- action label + icon, guessed from the command ------------------------
# Falls back to a generic icon + a cleaned-up version of the raw command
# for anything not matched below. Add more cases here as needed — this
# list is tailored to a typical i3 setup, not exhaustive.
describe() {
    local raw="$1"
    local label icon

    case "$raw" in
        *terminal*)                          label="terminal";            icon="utilities-terminal" ;;
        *thunar*|*Pcmanfm*|*nautilus*)       label="file manager";        icon="system-file-manager" ;;
        *mousepad*|*nvim*)                   label="text editor";         icon="accessories-text-editor" ;;
        *firefox*)                           label="browser";             icon="firefox" ;;
        *yazi*)                              label="file browser (cli)";  icon="utilities-terminal" ;;
        *htop*)                              label="system monitor";      icon="utilities-system-monitor" ;;
        *fastfetch*)                         label="system info";         icon="utilities-terminal" ;;
        *lock*)                              label="lock screen";         icon="system-lock-screen" ;;
        *powermenu*)                         label="power menu";          icon="system-shutdown" ;;
        *music*)                             label="music menu";          icon="multimedia-player" ;;
        *launcher*)                          label="app launcher";        icon="system-search" ;;
        *dashboard*)                         label="dashboard";           icon="utilities-system-monitor" ;;
        *clipboard*)                         label="clipboard menu";      icon="edit-copy" ;;
        *wallpaper*|*wallpicker*)            label="wallpaper picker";    icon="preferences-desktop-wallpaper" ;;
        *notifications*)                     label="notification list";   icon="preferences-desktop-notification" ;;
        *color-picker*)                      label="color picker";        icon="color-select" ;;
        *screenshot*shot-rofi*)              label="screenshot menu";     icon="camera-photo" ;;
        *screenshot*shot-screen*)            label="screenshot: screen";  icon="camera-photo" ;;
        *screenshot*shot-window*)            label="screenshot: window";  icon="camera-photo" ;;
        *screenshot*shot-area*)              label="screenshot: area";    icon="camera-photo" ;;
        *screenshot*shot-in3*)               label="screenshot: 3s timer";icon="camera-photo" ;;
        *screenshot*shot-in10*)              label="screenshot: 10s timer"; icon="camera-photo" ;;
        *playerctl*next*)                    label="next track";          icon="media-skip-forward" ;;
        *playerctl*previous*)                label="previous track";      icon="media-skip-backward" ;;
        *playerctl*play-pause*)              label="play / pause";        icon="media-playback-start" ;;
        *"fullscreen toggle"*)               label="fullscreen";          icon="view-fullscreen" ;;
        *"kill"*)                            label="close window";        icon="window-close" ;;
        *"split h"*)                         label="split horizontal";    icon="view-restore" ;;
        *"split v"*)                         label="split vertical";      icon="view-restore" ;;
        *"layout stacking"*)                 label="layout: stacking";    icon="view-list" ;;
        *"layout tabbed"*)                   label="layout: tabbed";      icon="view-list" ;;
        *"layout toggle split"*)             label="layout: toggle split"; icon="view-list" ;;
        *"floating toggle"*)                 label="floating toggle";     icon="window-restore" ;;
        *"focus mode_toggle"*)               label="toggle tiling/floating focus"; icon="window-restore" ;;
        *"focus parent"*)                    label="focus parent";        icon="input-keyboard" ;;
        *"focus child"*)                     label="focus child";         icon="input-keyboard" ;;
        *"focus "*)                          label="change focus";        icon="input-keyboard" ;;
        *"move container to workspace"*)     label="move to workspace";   icon="send-to" ;;
        *"move "*)                           label="move window";         icon="input-keyboard" ;;
        *"workspace number"*)                label="switch workspace";    icon="view-grid" ;;
        *"mode \"Resize\""*)                 label="resize mode";         icon="transform-scale" ;;
        *"mode \"Move\""*)                   label="move mode";           icon="transform-move" ;;
        *"\$mode_gaps"*|*"mode \"\$mode"*)   label="gaps mode";           icon="preferences-desktop" ;;
        *reload*)                            label="reload i3";           icon="view-refresh" ;;
        *restart*)                           label="restart i3";          icon="system-reboot" ;;
        *"exit"*)                            label="exit i3";             icon="system-shutdown" ;;
        *)
            # generic fallback: strip common wrapper syntax and show
            # whatever's left as the label
            label="$raw"
            label="${label//\$exec/}"
            label="${label//exec --no-startup-id/}"
            label="$(echo "$label" | sed -E 's/^[[:space:]]+//; s/"//g')"
            [[ ${#label} -gt 40 ]] && label="${label:0:37}..."
            icon="applications-system"
            ;;
    esac

    printf '%s\x1f%s' "$label" "$icon"
}

# --- parse the config: top-level bindsym lines only (skips anything -------
# inside a mode "..." { } block, since those keys only apply while
# already in that mode, which would be confusing mixed into a flat list) --
mapfile -t BIND_LINES < <(awk '
    /^[[:space:]]*mode[[:space:]]+"/ { depth++; next }
    depth > 0 { if ($0 ~ /}/) depth--; next }
    /^[[:space:]]*bindsym[[:space:]]+/ { print }
' "$I3_CONFIG")

if [[ ${#BIND_LINES[@]} -eq 0 ]]; then
    rofi -theme "$THEME" -e "no bindsym lines found in ${I3_CONFIG}"
    exit 1
fi

TMP_ENTRIES=$(mktemp)
trap 'rm -f "$TMP_ENTRIES"' EXIT

for line in "${BIND_LINES[@]}"; do
    rest="${line#*bindsym}"
    rest="$(echo "$rest" | sed -E 's/^[[:space:]]+//')"
    key="${rest%%[[:space:]]*}"
    cmd="${rest#"$key"}"
    cmd="$(echo "$cmd" | sed -E 's/^[[:space:]]+//')"

    fkey=$(friendly_key "$key")
    IFS=$'\x1f' read -r label icon <<< "$(describe "$cmd")"

    display=$(printf '<span color="#ffffff">%-28s</span> <span color="#ffffffb3">%s</span>' "$fkey" "$label")
    printf '%s\0icon\x1f%s\n' "$display" "$icon" >> "$TMP_ENTRIES"
done

rofi -dmenu -show-icons -theme "$THEME" -p "" < "$TMP_ENTRIES" > /dev/null
