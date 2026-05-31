#!/usr/bin/env bash
# setup.sh - Gyst Nix Arch Setup
# Main entry point for installing and configuring the desktop environment.
set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
PROJECT_DIR="$(dirname "$SCRIPT_DIR")"

source "$SCRIPT_DIR/install-nix.sh"
source "$SCRIPT_DIR/install-pacman.sh"
source "$SCRIPT_DIR/verify.sh"

echo "╔══════════════════════════════════════╗"
echo "║   Gyst Nix Arch - Desktop Setup     ║"
echo "╚══════════════════════════════════════╝"
echo ""

# Step 1: Install Nix (skip if present)
install_nix

# Step 2: Install Home Manager (skip if present)
install_home_manager

# Step 3: Configure home.nix with actual username
configure_user

# Step 4: Apply Home Manager configuration
echo "==> Applying Home Manager configuration..."
home-manager switch --flake "$PROJECT_DIR#$(whoami)"

# Step 5: Install pacman fallback packages
install_pacman_packages

# Step 6: Enable systemd services
enable_services

# Step 7: Verify installation
verify_installation

echo ""
echo "Setup complete! Log out and back in for all changes to take effect."
