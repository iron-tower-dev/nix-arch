# What Is Nix?

Nix is a package manager. It's not a Linux distribution — it runs alongside your existing Arch Linux system and its native package manager, pacman.

Think of Nix as a second package manager that gives you reproducibility, atomic upgrades, and easy rollbacks. You keep pacman for system-level things (kernel, drivers, systemd services) and use Nix for everything else.

## Key Principles

### Reproducibility

Every Nix package is built from a precise recipe that specifies exact dependencies. If a package builds on your machine today, it will build the same way tomorrow, next month, or on a different machine entirely.

No more "works on my machine" problems. Two people installing the same Nix package get bit-for-bit identical results.

### Declarative Configuration

Instead of running install commands one by one, you describe what you want in a configuration file. Nix figures out how to make it happen.

```nix
# You declare what you want:
home.packages = [ pkgs.kitty pkgs.neovim pkgs.ripgrep ];

# Nix installs exactly those packages — nothing more, nothing less.
```

### Atomic Upgrades

When you upgrade packages, Nix builds the new versions alongside the old ones. The switch to the new versions happens in one atomic step. If your system loses power mid-upgrade, you still have a working setup — either the old version or the new one, never a broken in-between state.

### Rollbacks

Every time you change your installed packages, Nix saves the previous state as a "generation." You can roll back to any previous generation instantly.

Broke something after an upgrade? One command takes you back to the working state.

## How Nix Coexists with Pacman

On Arch Linux, both package managers live side by side without conflict:

- **pacman** installs packages to `/usr/bin/`, `/usr/lib/`, etc.
- **Nix** installs packages to `/nix/store/` and links them into your user profile

They don't interfere with each other. A Nix-installed `neovim` and a pacman-installed `neovim` can exist on the same system (though you'd typically pick one).

Your PATH is set up so Nix packages take priority, but you can adjust this if needed.

## The Nix Store

All Nix packages live in `/nix/store/`. Each package gets its own directory with a unique hash in the name:

```
/nix/store/abc123...-kitty-0.35.1/
/nix/store/def456...-neovim-0.10.0/
/nix/store/ghi789...-ripgrep-14.1.0/
```

The hash is computed from the package's build recipe and all its dependencies. This means:

- Two different versions of the same package have different hashes and coexist peacefully
- If nothing in the recipe changes, the hash stays the same — guaranteeing reproducibility
- Packages never overwrite each other

You don't interact with `/nix/store/` directly. Nix manages it for you.

## Profiles and Generations

A **profile** is your personal set of installed packages. When you install or remove a package, Nix creates a new **generation** of your profile.

### Listing Generations

```bash
nix profile history
```

Expected output:

```
Version 1 (2024-01-15):
  flake:nixpkgs#kitty: ∅ → 0.35.1

Version 2 (2024-01-15):
  flake:nixpkgs#neovim: ∅ → 0.10.0

Version 3 (2024-01-16):
  flake:nixpkgs#ripgrep: ∅ → 14.1.0
```

Each version is a snapshot of your installed packages at that point in time.

### Rolling Back

To roll back to the previous generation:

```bash
nix profile rollback
```

To roll back to a specific generation:

```bash
nix profile rollback --to 2
```

This instantly restores your package set to that earlier state. The newer generations still exist until you garbage collect them.

## When to Use Nix vs Pacman

Here's a simple rule of thumb:

| Use Nix for | Use pacman for |
|-------------|----------------|
| Desktop applications (kitty, neovim, rofi) | Kernel and kernel modules |
| Development tools (compilers, linters) | Drivers (GPU, network) |
| Fonts and themes | systemd services (NetworkManager, bluetooth) |
| CLI utilities (ripgrep, fd, bat) | Boot infrastructure (GRUB, mkinitcpio) |
| Language toolchains (rustc, node, python) | PAM modules (gnome-keyring) |

**Why the split?** Nix on Arch Linux (as opposed to NixOS) can't manage kernel modules, systemd services, or boot configuration. Those need deep system integration that only the native package manager provides.

Everything else — especially user-facing applications and development tools — works great with Nix and benefits from its reproducibility and rollback features.

## Imperative vs Declarative Management

Nix supports two styles of package management:

### Imperative (nix profile)

You run commands to install and remove packages one at a time, just like pacman:

```bash
nix profile install nixpkgs#ripgrep
nix profile remove ripgrep
```

This is simple and familiar. Good for trying things out or managing a few packages.

### Declarative (Home Manager)

You list all your packages in a configuration file (`home.nix`), and a single command applies the entire desired state:

```bash
# Edit home.nix to add/remove packages, then:
home-manager switch
```

Home Manager installs what's missing, removes what's no longer listed, and deploys your dotfiles — all in one atomic operation.

**This project uses the declarative approach** via Home Manager. Your entire desktop environment is defined in configuration files that you can version control, share, and reproduce on any machine.

## Try It

If Nix is already installed on your system, try listing your current profile:

```bash
nix profile list
```

If you see output, you have packages installed. If it's empty, that's fine — the next guide covers how to install packages.

## What's Next

Continue to [02 - Package Operations](02-package-operations.md) to learn how to search, install, update, and remove packages with Nix.
