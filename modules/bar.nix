# modules/bar.nix
# Waybar status bar for Wayland
# Provides: waybar package, config.jsonc, and style.css
{ config, pkgs, ... }:
{
  home.packages = [ pkgs.waybar ];

  # Waybar configuration
  xdg.configFile."waybar/config.jsonc".source = ../config/waybar/config.jsonc;
  xdg.configFile."waybar/style.css".source = ../config/waybar/style.css;
}
