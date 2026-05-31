# modules/launcher.nix
# Rofi application launcher for Wayland
# Provides: rofi-wayland package, config.rasi, and launcher scripts
{ config, pkgs, ... }:
{
  home.packages = [ pkgs.rofi-wayland ];

  # Rofi configuration
  xdg.configFile."rofi/config.rasi".source = ../config/rofi/config.rasi;

  # Rofi scripts (executable)
  xdg.configFile."rofi/scripts/clipboard.sh" = {
    source = ../config/rofi/scripts/clipboard.sh;
    executable = true;
  };

  xdg.configFile."rofi/scripts/power-menu.sh" = {
    source = ../config/rofi/scripts/power-menu.sh;
    executable = true;
  };

  xdg.configFile."rofi/scripts/theme-switcher.sh" = {
    source = ../config/rofi/scripts/theme-switcher.sh;
    executable = true;
  };
}
