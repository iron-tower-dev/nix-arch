# Wallpaper daemon
#
# Note: hyprpaper is managed in window-manager.nix alongside hyprland,
# since the wallpaper daemon is tightly coupled to the compositor.
# This module exists as a placeholder to maintain category separation
# in home.nix imports.
{ config, pkgs, ... }:
{
  # hyprpaper package and config are declared in modules/window-manager.nix
}
