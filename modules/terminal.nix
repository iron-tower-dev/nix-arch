# modules/terminal.nix
# Kitty GPU-accelerated terminal emulator
{ config, pkgs, ... }:
{
  home.packages = [ pkgs.kitty ];

  xdg.configFile."kitty/kitty.conf".source = ../config/kitty/kitty.conf;
}
