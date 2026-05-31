#!/usr/bin/env bash
# Rofi clipboard history utility
# Displays clipboard history via cliphist and Rofi dmenu mode.
# Selected item is decoded and copied to the active clipboard.
# Invoked by WM keybinding (Super+V).

set -euo pipefail

# Check dependencies
if ! command -v cliphist &>/dev/null; then
    notify-send "Clipboard" "cliphist not found" 2>/dev/null
    exit 1
fi

if ! command -v rofi &>/dev/null; then
    echo "Error: rofi not found in PATH" >&2
    exit 1
fi

if ! command -v wl-copy &>/dev/null; then
    echo "Error: wl-copy not found in PATH (install wl-clipboard)" >&2
    exit 1
fi

# Display clipboard history via Rofi and copy selected item
cliphist list | rofi -dmenu -p "Clipboard" \
    -theme-str 'window { width: 600px; } listview { lines: 10; }' \
    | cliphist decode | wl-copy
