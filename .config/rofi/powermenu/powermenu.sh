#!/usr/bin/env bash
#
# powermenu.sh — vertical rofi list: Shutdown / Reboot / Logout / Lock.
# Shutdown/Reboot/Logout each show a Yes/No confirmation before acting.
# Lock skips confirmation since it's non-destructive
#
# Requirements: rofi, systemd

set -uo pipefail

THEME_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
MENU_THEME="${THEME_DIR}/powermenu.rasi"
CONFIRM_THEME="${THEME_DIR}/powermenu-confirm.rasi"

# Point this at your own lock script if you have one — e.g. the
# LOCK_CMD="${LOCK_CMD:-i3lock}"
LOCK_CMD=~/.config/i3/scripts/lock.sh


build_entries() {
    printf '%s\0icon\x1f%s\n' "Shutdown" "system-shutdown"
    printf '%s\0icon\x1f%s\n' "Reboot"   "system-reboot"
    printf '%s\0icon\x1f%s\n' "Logout"   "system-log-out"
    printf '%s\0icon\x1f%s\n' "Lock"     "system-lock-screen"
}

confirm() {
    local question="$1"
    local answer
    answer=$(printf 'Yes\nNo\n' | rofi -dmenu -theme "$CONFIRM_THEME" -mesg "$question" -p "")
    [[ "$answer" == "Yes" ]]
}

selection=$(build_entries | rofi -dmenu -show-icons -theme "$MENU_THEME" -p "")

[[ -z "$selection" ]] && exit 0

case "$selection" in
    Shutdown)
        confirm "Shut down the system?" && systemctl poweroff
        ;;
    Reboot)
        confirm "Reboot the system?" && systemctl reboot
        ;;
    Logout)
        confirm "Log out of i3?" && i3-msg exit
        ;;
    Lock)
        "$LOCK_CMD"
        ;;
esac
