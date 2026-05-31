# Package Operations

This guide covers day-to-day package management with Nix: searching, installing, listing, removing, updating, running temporarily, and cleaning up.

All commands use the modern `nix` CLI (enabled by the flakes experimental feature). If a command doesn't work, make sure flakes are enabled in `/etc/nix/nix.conf`.

## Searching for Packages

Use `nix search nixpkgs` to find packages in the Nix package repository:

```bash
nix search nixpkgs ripgrep
```

Expected output:

```
* legacyPackages.x86_64-linux.ripgrep (14.1.0)
  A utility that combines the usability of The Silver Searcher with the raw speed of grep

* legacyPackages.x86_64-linux.ripgrep-all (1.0.0-alpha.5)
  Ripgrep, but also search in PDFs, E-Books, Office documents, zip, tar.gz, and more
```

Each result shows the package attribute path, version, and description.

### Search Tips

Search by name or description keywords:

```bash
# Find terminal emulators
nix search nixpkgs terminal emulator

# Find a specific tool
nix search nixpkgs "file manager"

# Find fonts
nix search nixpkgs nerd-fonts
```

The search is case-insensitive and matches against both package names and descriptions.

## Installing Packages

Install a package with `nix profile install`:

```bash
nix profile install nixpkgs#ripgrep
```

The format is `nixpkgs#<package-name>`. After installation, the package is immediately available in your PATH.

### Example: Installing a CLI Tool

```bash
nix profile install nixpkgs#fd
```

Verify it works:

```bash
fd --version
```

```
fd 10.2.0
```

### Example: Installing a GUI Application

```bash
nix profile install nixpkgs#firefox
```

Firefox is now available from your application launcher and terminal.

### Example: Installing a Font

```bash
nix profile install nixpkgs#nerd-fonts.jetbrains-mono
```

The font files are installed into your Nix profile and made available to applications through fontconfig.

### Try It

Install a small utility and confirm it works:

```bash
nix profile install nixpkgs#bat
bat --version
```

```
bat 0.24.0
```

`bat` is a `cat` replacement with syntax highlighting. You can remove it later if you don't want to keep it.

## Listing Installed Packages

See what's currently installed in your profile:

```bash
nix profile list
```

Expected output:

```
Index:  Name:                 Flake reference:              Store paths:
0       ripgrep               flake:nixpkgs#ripgrep         /nix/store/...-ripgrep-14.1.0
1       fd                    flake:nixpkgs#fd              /nix/store/...-fd-10.2.0
2       bat                   flake:nixpkgs#bat             /nix/store/...-bat-0.24.0
```

The columns tell you:

- **Index** — A number used to reference the package in other commands
- **Name** — The package name
- **Flake reference** — Where the package came from
- **Store paths** — The location in `/nix/store/` where the package lives

## Removing Packages

Remove a package by its name:

```bash
nix profile remove bat
```

Or by its index number from `nix profile list`:

```bash
nix profile remove 2
```

The package is unlinked from your profile immediately. The files remain in `/nix/store/` until you run garbage collection (covered below).

### Try It

Remove the `bat` package you installed earlier:

```bash
nix profile remove bat
bat --version
```

```
bash: bat: command not found
```

## Updating Packages

### Update All Packages

To update every package in your profile to the latest version available in nixpkgs:

```bash
nix profile upgrade '.*'
```

The `'.*'` is a regex that matches all package names. Nix fetches the latest nixpkgs, rebuilds any packages that have newer versions, and switches your profile atomically.

### Update a Single Package

To update just one package:

```bash
nix profile upgrade ripgrep
```

Or by index:

```bash
nix profile upgrade 0
```

### What Happens During an Update

1. Nix checks if a newer version exists in nixpkgs
2. If yes, it downloads or builds the new version
3. Your profile switches to include the new version
4. The old version stays in `/nix/store/` (for rollback) until garbage collected

If something breaks after an update, roll back:

```bash
nix profile rollback
```

## Running a Package Temporarily

Want to try a tool without installing it permanently? Use `nix run`:

```bash
nix run nixpkgs#cowsay -- "Hello from Nix"
```

Expected output:

```
 ________________
< Hello from Nix >
 ----------------
        \   ^__^
         \  (oo)\_______
            (__)\       )\/\
                ||----w |
                ||     ||
```

The package is downloaded, executed, and then it's gone from your PATH. Nothing is added to your profile.

### More Examples

```bash
# Check disk usage with a fancy tool
nix run nixpkgs#du-dust

# Run a specific version of Python
nix run nixpkgs#python3 -- --version

# Quick HTTP server
nix run nixpkgs#python3 -- -m http.server 8080
```

### When to Use nix run

- Trying out a tool before deciding to install it
- Running a one-off command you won't need again
- Using a tool that's only needed for a single task

If you find yourself running the same `nix run` command repeatedly, just install the package instead.

## Garbage Collection

Over time, old package versions accumulate in `/nix/store/`. Garbage collection reclaims that disk space.

### Basic Garbage Collection

Remove store paths not referenced by any profile generation:

```bash
nix-collect-garbage
```

This is safe — it only removes packages that no current or previous generation references.

### Aggressive Garbage Collection

Delete all old generations first, then collect garbage:

```bash
nix-collect-garbage -d
```

This removes all previous generations (so you can no longer roll back) and then cleans up everything unreferenced. Use this when you're confident your current setup is good and want to reclaim maximum disk space.

### Check Disk Usage

See how much space the Nix store is using:

```bash
du -sh /nix/store
```

```
12G    /nix/store
```

After garbage collection:

```bash
nix-collect-garbage -d
du -sh /nix/store
```

```
4.2G   /nix/store
```

### Try It

Check your store size, run garbage collection, and see how much space you recovered:

```bash
du -sh /nix/store
nix-collect-garbage
du -sh /nix/store
```

## Quick Reference

| Task | Command |
|------|---------|
| Search for a package | `nix search nixpkgs <query>` |
| Install a package | `nix profile install nixpkgs#<package>` |
| List installed packages | `nix profile list` |
| Remove a package | `nix profile remove <name or index>` |
| Update all packages | `nix profile upgrade '.*'` |
| Update one package | `nix profile upgrade <name or index>` |
| Run without installing | `nix run nixpkgs#<package>` |
| Roll back last change | `nix profile rollback` |
| Garbage collect | `nix-collect-garbage` |
| Garbage collect aggressively | `nix-collect-garbage -d` |

## What's Next

Continue to [03 - Temporary Environments](03-temporary-environments.md) to learn how to create shell environments with multiple packages for development tasks.
