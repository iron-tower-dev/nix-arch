# modules/themes.nix
# Theme packages and deployment
# Provides: papirus-icon-theme, bibata-cursors, theme definitions, theme-switcher script
{ config, pkgs, ... }:
{
  home.packages = [
    pkgs.papirus-icon-theme
    pkgs.bibata-cursors
  ];

  # Deploy theme definitions to ~/.config/gyst/themes/
  home.file.".config/gyst/themes/catppuccin-mocha" = {
    source = ../themes/catppuccin-mocha;
    recursive = true;
  };

  home.file.".config/gyst/themes/gruvbox-dark" = {
    source = ../themes/gruvbox-dark;
    recursive = true;
  };

  home.file.".config/gyst/themes/tokyo-night-dark" = {
    source = ../themes/tokyo-night-dark;
    recursive = true;
  };

  # Deploy theme-switcher script to ~/.local/bin/
  home.file.".local/bin/theme-switcher" = {
    source = ../config/scripts/theme-switcher.sh;
    executable = true;
  };
}
