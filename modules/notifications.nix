# modules/notifications.nix
# Mako notification daemon for Wayland
# Provides: mako package and notification config
{ config, pkgs, ... }:
{
  home.packages = [ pkgs.mako ];

  # Mako configuration
  xdg.configFile."mako/config".source = ../config/mako/config;
}
