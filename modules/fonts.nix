# modules/fonts.nix
# Nerd Fonts (JetBrainsMono) - patched programming font with icons
{ config, pkgs, ... }:
{
  home.packages = [ pkgs.nerd-fonts.jetbrains-mono ];
}
