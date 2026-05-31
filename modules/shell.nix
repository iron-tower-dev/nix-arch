# modules/shell.nix
# Shell profile configuration
# Adds ~/.local/bin to PATH and ensures Nix profile is sourced
{ config, pkgs, ... }:
{
  # Add ~/.local/bin to PATH (for theme-switcher and other user scripts)
  home.sessionPath = [
    "$HOME/.local/bin"
  ];

  # Session variables for consistent environment
  home.sessionVariables = {
    EDITOR = "nvim";
    VISUAL = "nvim";
    TERMINAL = "kitty";
  };
}
