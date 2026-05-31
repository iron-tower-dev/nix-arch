# modules/editor.nix
# Neovim extensible text editor
{ config, pkgs, ... }:
{
  home.packages = [ pkgs.neovim ];

  xdg.configFile."nvim" = {
    source = ../config/nvim;
    recursive = true;
  };
}
