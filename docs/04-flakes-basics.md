# Flakes Basics

A flake is a self-contained Nix project with pinned dependencies. It's the modern way to make Nix projects reproducible and shareable.

If you give someone your `flake.nix` and `flake.lock`, they get the exact same packages you have. Every time, on any machine.

## Why flakes exist

Before flakes, Nix projects had two problems:

1. **No pinning** — builds could pull different versions of nixpkgs depending on when you ran them
2. **Impure evaluation** — Nix expressions could read arbitrary files or environment variables, making results unpredictable

Flakes solve both. A flake declares its dependencies explicitly, locks them to specific revisions, and evaluates hermetically (no sneaking in outside state).

## Structure of flake.nix

Every flake has a `flake.nix` file at the project root. Here's the anatomy:

```nix
{
  # A human-readable description of what this flake does
  description = "My project development environment";

  # Inputs: where this flake gets its dependencies
  inputs = {
    # nixpkgs is the main package repository
    # "github:NixOS/nixpkgs/nixos-unstable" means:
    #   fetch from GitHub, the NixOS/nixpkgs repo, branch nixos-unstable
    nixpkgs.url = "github:NixOS/nixpkgs/nixos-unstable";
  };

  # Outputs: what this flake provides to the world
  # The function receives all resolved inputs as arguments
  outputs = { self, nixpkgs }:
    let
      system = "x86_64-linux";
      pkgs = nixpkgs.legacyPackages.${system};
    in {
      # A development shell — activated with `nix develop`
      devShells.${system}.default = pkgs.mkShell {
        packages = [
          pkgs.nodejs
          pkgs.typescript
        ];
      };
    };
}
```

Three sections, that's it:

- **description** — what this project is
- **inputs** — external dependencies (usually just nixpkgs)
- **outputs** — what the flake produces (dev shells, packages, apps)

## flake.lock — pinning dependencies

When you first use a flake, Nix creates a `flake.lock` file. This records the exact Git revision of each input:

```json
{
  "nodes": {
    "nixpkgs": {
      "locked": {
        "lastModified": 1718530797,
        "narHash": "sha256-...",
        "owner": "NixOS",
        "repo": "nixpkgs",
        "rev": "abc123def456...",
        "type": "github"
      }
    }
  }
}
```

This means everyone using your project gets the same nixpkgs revision — the same package versions, the same build results. Commit `flake.lock` to version control.

## Key commands

### Create a new flake

```bash
mkdir my-project && cd my-project
nix flake init
```

This generates a starter `flake.nix`. You'll usually replace its contents with your own.

### Update inputs

```bash
nix flake update
```

This fetches the latest revision of all inputs (e.g., the newest nixpkgs) and updates `flake.lock`. Run this when you want newer package versions.

### Inspect a flake

```bash
nix flake show
```

Shows what a flake provides — its dev shells, packages, and apps:

```
$ nix flake show
├───devShells
│   └───x86_64-linux
│       └───default: development environment 'nix-shell'
```

You can also inspect remote flakes:

```bash
nix flake show github:NixOS/nixpkgs
```

## Relationship to nix develop, nix build, nix run

Flakes define *what* is available. The `nix` commands *use* those definitions:

| Command | What it does | Flake output used |
|---------|-------------|-------------------|
| `nix develop` | Drops you into a dev shell with tools available | `devShells.<system>.default` |
| `nix build` | Builds a package and puts the result in `./result` | `packages.<system>.default` |
| `nix run` | Builds and immediately runs a package | `packages.<system>.default` |

For development work, `nix develop` is the one you'll use most. It reads the `devShells` output from your `flake.nix` and gives you a shell with all the declared tools.

```bash
$ nix develop
$ node --version
v20.15.0
$ tsc --version
Version 5.5.2
```

## Complete example — copy and use

Create a directory, drop this `flake.nix` in it, and you have a working dev environment:

```bash
mkdir my-dev-env && cd my-dev-env
```

Create `flake.nix`:

```nix
{
  description = "Example dev environment with Python and ripgrep";

  inputs = {
    nixpkgs.url = "github:NixOS/nixpkgs/nixos-unstable";
  };

  outputs = { self, nixpkgs }:
    let
      system = "x86_64-linux";
      pkgs = nixpkgs.legacyPackages.${system};
    in {
      devShells.${system}.default = pkgs.mkShell {
        packages = [
          pkgs.python3
          pkgs.ripgrep
          pkgs.jq
        ];

        # This runs when you enter the shell
        shellHook = ''
          echo "Dev environment ready: python3, rg, jq"
        '';
      };
    };
}
```

Now activate it:

```bash
$ nix develop
Dev environment ready: python3, rg, jq

$ python3 --version
Python 3.12.4

$ rg --version
ripgrep 14.1.0

$ jq --version
jq-1.7.1
```

Exit with `Ctrl+D` or `exit`. The tools are gone from your PATH, but the flake is ready to use again anytime.

## Try it

1. Create a new directory and run `nix flake init` — look at the generated `flake.nix`
2. Replace it with the example above and run `nix develop`
3. Verify the tools are available, then exit and confirm they're gone
4. Run `nix flake show` to see what your flake provides
5. Run `nix flake update` and check how `flake.lock` changes

## What's next

Now that you understand flakes, you're ready to build real project-specific development environments — see [05-dev-environments.md](05-dev-environments.md).
