#!/usr/bin/env bash
# verify.sh - Post-installation verification
# Sourced by setup.sh, not run directly.

verify_installation() {
  local binaries=("hyprland" "kitty" "nvim" "rofi" "waybar" "mako" "grimblast" "cliphist" "hyprlock" "hypridle")
  local missing=()
  local found=0

  echo "==> Verifying installation..."
  for bin in "${binaries[@]}"; do
    if command -v "$bin" &>/dev/null; then
      echo "  ✓ $bin"
      ((found++))
    else
      echo "  ✗ $bin (not found)"
      missing+=("$bin")
    fi
  done

  echo ""
  echo "  Found: $found/${#binaries[@]}"

  if [[ ${#missing[@]} -gt 0 ]]; then
    echo "  Missing: ${missing[*]}"
    echo "  Some packages may need a shell restart to appear in PATH"
    return 1
  fi

  echo "  All packages verified!"
  return 0
}
