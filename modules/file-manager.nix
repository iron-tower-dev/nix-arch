# Graphical file manager
{ config, pkgs, ... }:
{
  home.packages = [
    pkgs.xfce.thunar
  ];
}
