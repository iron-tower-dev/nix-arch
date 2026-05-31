{ config, pkgs, ... }:
{
  imports = [
    ./modules/window-manager.nix
    ./modules/terminal.nix
    ./modules/editor.nix
    ./modules/launcher.nix
    ./modules/bar.nix
    ./modules/notifications.nix
    ./modules/screenshot.nix
    ./modules/clipboard.nix
    ./modules/lock.nix
    ./modules/wallpaper.nix
    ./modules/file-manager.nix
    ./modules/fonts.nix
    ./modules/themes.nix
    ./modules/shell.nix
  ];

  home.username = "user";
  home.homeDirectory = "/home/user";
  home.stateVersion = "24.05";

  programs.home-manager.enable = true;
}
