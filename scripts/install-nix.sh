#!/usr/bin/env bash
# install-nix.sh - Nix and Home Manager installation functions
# Sourced by setup.sh, not run directly.
set -euo pipefail

# Install Nix package manager (multi-user installation)
install_nix() {
  echo "==> Checking for Nix installation..."

  if command -v nix &>/dev/null; then
    echo "    Nix is already installed ($(nix --version)). Skipping."
    return 0
  fi

  echo "    Nix not found. Installing multi-user Nix..."

  # Download and run the official Nix installer
  if ! sh <(curl -L https://nixos.org/nix/install) --daemon; then
    echo "ERROR: Nix installation failed." >&2
    exit 1
  fi

  # Enable and start the nix-daemon service
  echo "    Enabling nix-daemon service..."
  if ! sudo systemctl enable --now nix-daemon.service; then
    echo "ERROR: Failed to enable nix-daemon service." >&2
    exit 1
  fi

  # Enable flakes and nix-command experimental features
  echo "    Enabling flakes in /etc/nix/nix.conf..."
  if ! grep -q "experimental-features" /etc/nix/nix.conf 2>/dev/null; then
    echo "experimental-features = nix-command flakes" | sudo tee -a /etc/nix/nix.conf >/dev/null
  fi

  # Source the Nix profile so nix is available in this session
  echo "    Sourcing Nix profile..."
  if [ -f /etc/profile.d/nix.sh ]; then
    # shellcheck disable=SC1091
    . /etc/profile.d/nix.sh
  elif [ -f "$HOME/.nix-profile/etc/profile.d/nix.sh" ]; then
    # shellcheck disable=SC1091
    . "$HOME/.nix-profile/etc/profile.d/nix.sh"
  else
    echo "ERROR: Could not find Nix profile script to source." >&2
    exit 1
  fi

  # Verify installation
  echo "    Verifying Nix installation..."
  if ! nix --version; then
    echo "ERROR: nix --version failed after installation." >&2
    exit 1
  fi

  echo "    Nix installed successfully."
}

# Install Home Manager using the flake-based method
install_home_manager() {
  echo "==> Checking for Home Manager..."

  if command -v home-manager &>/dev/null; then
    echo "    Home Manager is already installed. Skipping."
    return 0
  fi

  echo "    Installing Home Manager via flake..."

  if ! nix run github:nix-community/home-manager -- init; then
    echo "ERROR: Home Manager installation failed." >&2
    exit 1
  fi

  echo "    Home Manager installed successfully."
}

# Replace placeholder username in home.nix and flake.nix with actual user
configure_user() {
  local username
  local home_dir
  username="$(whoami)"
  home_dir="$HOME"

  echo "==> Configuring Home Manager for user: $username"

  local project_dir
  project_dir="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"

  local home_nix="$project_dir/home.nix"
  local flake_nix="$project_dir/flake.nix"

  # Replace placeholder username in home.nix
  if [ -f "$home_nix" ]; then
    echo "    Updating home.nix with username '$username'..."
    sed -i "s|home.username = \"user\"|home.username = \"$username\"|" "$home_nix"
    sed -i "s|home.homeDirectory = \"/home/user\"|home.homeDirectory = \"$home_dir\"|" "$home_nix"
  else
    echo "ERROR: home.nix not found at $home_nix" >&2
    exit 1
  fi

  # Replace placeholder username in flake.nix
  if [ -f "$flake_nix" ]; then
    echo "    Updating flake.nix with username '$username'..."
    sed -i "s|homeConfigurations.\"user\"|homeConfigurations.\"$username\"|" "$flake_nix"
  else
    echo "ERROR: flake.nix not found at $flake_nix" >&2
    exit 1
  fi

  echo "    User configuration complete."
}
