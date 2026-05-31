# Hyprland compositor and Hyprpaper wallpaper daemon
{ config, pkgs, ... }:
{
  home.packages = [
    pkgs.hyprland
    pkgs.hyprpaper
  ];

  xdg.configFile."hypr/hyprland.conf".source = ../config/hypr/hyprland.conf;
}
