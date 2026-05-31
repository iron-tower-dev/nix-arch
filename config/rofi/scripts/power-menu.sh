#!/usr/bin/env bash
# Rofi power menu utility
# Presents lock/logout/suspend/reboot/shutdown options via Rofi dmenu mode.
# Invoked by WM keybinding (Super+Escape).

set -euo pipefail

# Power menu options
declare -A POWER_OPTIONS=(
    ["  Lock"]="lock"
    ["  Logout"]="logout"
    ["  Suspend"]="suspend"
    ["  Reboot"]="reboot"
    ["  Shutdown"]="shutdown"
)

# Ordered list for display
MENU_ITEMS=(
    "  Lock"
    "  Logout"
    "  Suspend"
    "  Reboot"
    "  Shutdown"
)

# Display the power menu via Rofi
show_menu() {
    local selected
    selected=$(printf '%s\n' "${MENU_ITEMS[@]}" | rofi -dmenu \
        -p "Power" \
        -theme-str 'window { width: 300px; } listview { lines: 5; }' \
        -no-custom)

    [[ -z "$selected" ]] && exit 0

    local action="${POWER_OPTIONS[$selected]:-}"
    [[ -z "$action" ]] && exit 0

    execute_action "$action"
}

# Execute the selected power action
execute_action() {
    local action="$1"

    case "$action" in
        lock)
            if command -v hyprlock &>/dev/null; then
                hyprlock
            elif command -v swaylock &>/dev/null; then
                swaylock
            fi
            ;;
        logout)
            if command -v hyprctl &>/dev/null; then
                hyprctl dispatch exit
            fi
            ;;
        suspend)
            if command -v hyprlock &>/dev/null; then
                hyprlock &
                sleep 1
            fi
            systemctl suspend
            ;;
        reboot)
            systemctl reboot
            ;;
        shutdown)
            systemctl poweroff
            ;;
    esac
}

show_menu
