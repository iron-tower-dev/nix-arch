# Screen lock and idle daemon
{ config, pkgs, ... }:
{
  home.packages = [
    pkgs.hyprlock
    pkgs.hypridle
  ];

  xdg.configFile."hypr/hyprlock.conf".source = ../config/hypr/hyprlock.conf;
  xdg.configFile."hypr/hypridle.conf".source = ../config/hypr/hypridle.conf;
}
