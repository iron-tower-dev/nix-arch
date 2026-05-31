#!/usr/bin/env bash
# Rofi theme switching utility
# Lists available themes and applies the selected one.
# Invoked by WM keybinding (Super+T).

set -euo pipefail

# Theme directory
THEME_DIR="${THEME_DIR:-${HOME}/.config/gyst/themes}"
ACTIVE_THEME_FILE="${HOME}/.config/gyst/active-theme"

# Check dependencies
if ! command -v rofi &>/dev/null; then
    echo "Error: rofi not found in PATH" >&2
    exit 1
fi

# Get the currently active theme
current_theme=""
if [[ -f "$ACTIVE_THEME_FILE" ]]; then
    current_theme="$(cat "$ACTIVE_THEME_FILE")"
fi

# Get list of available themes
if [[ ! -d "$THEME_DIR" ]]; then
    notify-send "Theme Switcher" "No themes found in ${THEME_DIR}" 2>/dev/null
    exit 1
fi

available_themes=$(find "$THEME_DIR" -maxdepth 1 -mindepth 1 -type d -exec basename {} \; | sort)

if [[ -z "$available_themes" ]]; then
    notify-send "Theme Switcher" "No themes found in ${THEME_DIR}" 2>/dev/null
    exit 1
fi

# Format theme list for display, marking the current theme
format_themes() {
    local theme
    while IFS= read -r theme; do
        [[ -z "$theme" ]] && continue
        if [[ "$theme" == "$current_theme" ]]; then
            echo "  ${theme} (active)"
        else
            echo "  ${theme}"
        fi
    done <<< "$available_themes"
}

# Display theme list via Rofi
selected=$(format_themes | rofi -dmenu \
    -p "Theme" \
    -theme-str 'window { width: 400px; } listview { lines: 10; }' \
    -no-custom)

# If user cancelled (empty selection), exit
[[ -z "$selected" ]] && exit 0

# Extract theme name from selection (remove icon prefix and active indicator)
theme_name=$(echo "$selected" | sed 's/^[[:space:]]*[^ ]*[[:space:]]*//; s/ (active)$//')

# Validate and apply the selected theme
if [[ -z "$theme_name" ]]; then
    exit 0
fi

# Apply the theme using the theme-switcher script
theme_switcher="${HOME}/.local/bin/theme-switcher.sh"
if [[ -x "$theme_switcher" ]]; then
    "$theme_switcher" "$theme_name"
    notify-send "Theme Switcher" "Applied theme: ${theme_name}" 2>/dev/null || true
else
    notify-send "Theme Switcher" "theme-switcher.sh not found" 2>/dev/null || true
    exit 1
fi
