# Home Manager: Declarative User Environments

Home Manager lets you declare your entire user environment — packages, dotfiles, shell config — in a single Nix file. Instead of manually installing packages and copying config files, you describe what you want and Home Manager makes it happen.

This project uses Home Manager to manage your desktop environment. This guide explains how it works under the hood.

## What Home Manager Does

Home Manager reads your `home.nix` file and:

1. Installs all declared packages into your Nix profile
2. Deploys configuration files to their target locations (`~/.config/...`)
3. Sets up shell integrations, environment variables, and services
4. Creates a new **generation** — a snapshot of your entire user environment

Every time you run `home-manager switch`, you get a new generation. The previous one stays intact, ready for rollback if something goes wrong.

## Generations

A generation is a complete snapshot of your user environment at a point in time. Each `home-manager switch` creates a new one.

Think of generations like save points in a game. You can always go back to a previous save if the current state is broken.

```
Generation 1: kitty + neovim + waybar (initial setup)
Generation 2: kitty + neovim + waybar + rofi (added rofi)
Generation 3: kitty + neovim + waybar + rofi + mako (added mako)
         ↑ current
```

### Listing generations

See all your generations with:

```
$ home-manager generations
2024-06-15 14:32 : id 3 -> /nix/store/abc123...-home-manager-generation
2024-06-14 10:15 : id 2 -> /nix/store/def456...-home-manager-generation
2024-06-13 09:00 : id 1 -> /nix/store/ghi789...-home-manager-generation
```

Each line shows when the generation was created and its path in the Nix store. The most recent generation is at the top — that's your current active environment.

## Rolling Back

If an update breaks something, you can activate a previous generation. First, list your generations to find the one you want:

```
$ home-manager generations
2024-06-15 14:32 : id 3 -> /nix/store/abc123...-home-manager-generation
2024-06-14 10:15 : id 2 -> /nix/store/def456...-home-manager-generation
2024-06-13 09:00 : id 1 -> /nix/store/ghi789...-home-manager-generation
```

Then activate the previous generation by running its activation script:

```
$ /nix/store/def456...-home-manager-generation/activate
Starting Home Manager activation
...
Done. Generation 2 is now active.
```

This restores your packages and configs to exactly how they were at generation 2. Your `home.nix` file is unchanged — it still has the newer config. To make the rollback permanent, revert your `home.nix` changes and run `home-manager switch` again.

## Pinning Nixpkgs

Your `flake.lock` file pins the exact nixpkgs revision used by Home Manager. This means:

- Every `home-manager switch` uses the same package versions until you explicitly update
- You can share your config with another machine and get identical results
- No surprise updates — packages only change when you decide

Here's what a pinned input looks like in `flake.lock` (simplified):

```json
{
  "nodes": {
    "nixpkgs": {
      "locked": {
        "rev": "a1b2c3d4e5f6...",
        "type": "github",
        "owner": "NixOS",
        "repo": "nixpkgs"
      }
    }
  }
}
```

That `rev` field is the exact Git commit of nixpkgs. Every package version is determined by this single commit.

## Updating Packages

When you want newer package versions, update the flake lock:

```
$ nix flake update
```

This fetches the latest nixpkgs commit and updates `flake.lock`. Then apply it:

```
$ home-manager switch --flake .
```

Check that everything works. If it does, commit the updated lock file:

```
$ git add flake.lock
$ git commit -m "Update nixpkgs"
```

If something breaks after updating, you have two options:

1. Roll back to the previous generation (see above)
2. Revert `flake.lock` to the previous commit: `git checkout HEAD~1 -- flake.lock`

You can also update a single input instead of everything:

```
$ nix flake update nixpkgs
```

## Failure Behavior

If `home-manager switch` fails — maybe you have a typo in `home.nix` or a package doesn't exist — the previous generation stays active. Nothing changes on your system.

```
$ home-manager switch --flake .
error: attribute 'nonexistent-package' missing
(use '--show-trace' to show detailed location information)

$ home-manager generations
2024-06-15 14:32 : id 3 -> /nix/store/abc123...-home-manager-generation
```

Generation 3 is still active. Your configs are untouched. Fix the error in `home.nix` and try again.

This is one of the biggest advantages over manual package management. With pacman, a failed install can leave your system in a half-configured state. With Home Manager, it's all-or-nothing — either the entire new generation activates successfully, or nothing changes.

## Customizing Your Environment

### Adding packages

Edit `home.nix` (or the relevant module in `modules/`) and add packages:

```nix
home.packages = with pkgs; [
  firefox
  spotify
  obsidian
  ripgrep
  fd
];
```

Then apply:

```
$ home-manager switch --flake .
```

### Adding config files

Deploy a config file to `~/.config/` using `xdg.configFile`:

```nix
xdg.configFile."alacritty/alacritty.toml".source = ./config/alacritty/alacritty.toml;
```

Or generate content inline:

```nix
xdg.configFile."myapp/config.toml".text = ''
  [settings]
  theme = "dark"
  font_size = 14
'';
```

### Adding scripts

Put scripts in `~/.local/bin/`:

```nix
home.file.".local/bin/my-script" = {
  source = ./scripts/my-script.sh;
  executable = true;
};
```

### Applying changes

After any edit to `home.nix` or its modules:

```
$ home-manager switch --flake .
Starting Home Manager activation
Activating checkFilesChanged
Activating checkLinkTargets
Activating writeBoundary
Activating installPackages
...
Done.
```

A new generation is created. The previous one remains available for rollback.

## What's Next

You now understand the core Nix workflow for this project:

- **Packages**: installed declaratively via Home Manager (`home.nix`)
- **Configs**: deployed as static files via `xdg.configFile`
- **Dev environments**: isolated per-project via DevShells (`flake.nix`)
- **Rollback**: always available via generations

Check the project's `README.md` for quickstart instructions, or browse the `templates/` directory for ready-to-use development environment flakes.
