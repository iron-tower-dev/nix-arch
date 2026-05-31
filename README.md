# Gyst Nix Arch

Declarative Arch Linux desktop environment using Nix, Home Manager, and flakes.

This project installs and configures a complete Hyprland-based Wayland desktop declaratively. Instead of imperative shell scripts, your entire desktop — packages, configs, themes — is defined in Nix and applied atomically with `home-manager switch`. System-level packages that require kernel modules or systemd services fall back to pacman with clear documentation of why.

## Prerequisites

- Arch Linux installation (base system with a user account)
- Internet connection
- sudo access

## Quickstart

```bash
git clone <repo-url> ~/projects/gyst-nix-arch
cd ~/projects/gyst-nix-arch
./scripts/setup.sh
```

The setup script handles everything: installing Nix, setting up Home Manager, deploying your desktop configuration, and installing system-level packages via pacman where needed.

## What Gets Installed

**Via Nix (declarative, reproducible):**
- Hyprland — Wayland compositor
- Kitty — GPU-accelerated terminal
- Neovim — Text editor with LSP, completion, treesitter
- Rofi — Application launcher, power menu, clipboard history
- Waybar — Status bar
- Mako — Notification daemon
- Grimblast — Screenshots
- Cliphist — Clipboard history
- Hyprlock / Hypridle — Screen lock and idle management
- Hyprpaper — Wallpaper
- Thunar — File manager
- JetBrainsMono Nerd Font
- Papirus icons, Bibata cursors

**Via pacman (system-level, requires systemd/kernel):**
- PipeWire + WirePlumber — Audio
- NetworkManager — Networking
- Bluez + Blueman — Bluetooth
- GNOME Keyring — Secrets management
- TLP — Power management
- XDG Desktop Portals — Wayland integration

## Directory Layout

```
gyst-nix-arch/
├── flake.nix          # Nix flake definition (inputs + home-manager config)
├── flake.lock         # Pinned dependency versions
├── home.nix           # Home Manager entry point (imports all modules)
├── modules/           # Home Manager modules by category
├── config/            # Static configuration files (hypr, kitty, nvim, etc.)
├── themes/            # Theme definitions (TOML format)
├── scripts/           # Setup and utility scripts
├── templates/         # Dev environment flake templates
├── packages.toml      # Package registry (what's installed, by which manager, why)
└── docs/              # Documentation guides
```

## Documentation

| Guide | Description |
|-------|-------------|
| [01 — What is Nix?](docs/01-what-is-nix.md) | Nix principles, how it coexists with pacman, when to use which |
| [02 — Package Operations](docs/02-package-operations.md) | Search, install, remove, update, garbage collection |
| [03 — Temporary Environments](docs/03-temporary-environments.md) | `nix shell` for trying tools without installing them |
| [04 — Flakes Basics](docs/04-flakes-basics.md) | What flakes are, flake.nix structure, lock files |
| [05 — Dev Environments](docs/05-dev-environments.md) | Project-specific DevShells with `nix develop` and direnv |
| [06 — Home Manager](docs/06-home-manager.md) | Generations, rollback, updating your configuration |

## Theme Switching

Three themes are included: Catppuccin Mocha, Gruvbox Dark, and Tokyo Night Dark.

Switch themes on the fly:

```bash
theme-switcher catppuccin-mocha
theme-switcher gruvbox-dark
theme-switcher tokyo-night-dark
```

The theme switcher updates colors across Kitty, Waybar, Mako, and other apps, then sends reload signals. No rebuild needed.

## Dev Environment Templates

Ready-to-use flake templates for common languages. Copy one into your project to get an isolated development environment:

```bash
# Python (includes black, ruff, pytest, auto-venv)
cp templates/python/* myproject/

# Rust (includes rust-analyzer, clippy, cargo-watch)
cp templates/rust/* myproject/

# Node.js (includes typescript, eslint)
cp templates/nodejs/* myproject/

# Go (includes gopls, golangci-lint, delve)
cp templates/go/* myproject/
```

Then activate with `nix develop` or automatically via direnv (`.envrc` included).

## Rollback

Every `home-manager switch` creates a new generation. If something breaks, roll back:

```bash
# List generations
home-manager generations

# Activate a previous generation (copy the path from the list above)
/nix/store/...-home-manager-generation/activate
```

The previous state is always preserved until you run garbage collection.
