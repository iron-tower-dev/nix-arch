# Screenshot tools: grimblast for screen capture, wl-clipboard for clipboard integration
{ config, pkgs, ... }:
{
  home.packages = [
    pkgs.grimblast
    pkgs.wl-clipboard
  ];
}
