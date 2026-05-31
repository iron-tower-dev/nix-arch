# Clipboard history manager
{ config, pkgs, ... }:
{
  home.packages = [
    pkgs.cliphist
  ];
}
