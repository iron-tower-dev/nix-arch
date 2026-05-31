# Development Environments with Nix

Nix lets you create project-specific development environments called DevShells. Each project gets its own compilers, tools, and libraries — isolated from your system and from other projects.

No more "works on my machine" problems. No more conflicting Python versions across projects.

## What is a DevShell?

A DevShell is a project-local environment defined in a `flake.nix` file. When you activate it, Nix puts the declared tools into your PATH and runs any setup commands you've configured.

Key properties:

- Tools are available only inside the shell (they don't pollute your system)
- Everyone who uses the same `flake.nix` gets identical tool versions
- Entering the shell is instant after the first build (everything is cached)
- Exiting the shell removes the tools from your PATH

## Python DevShell Example

Create a `flake.nix` in your Python project directory:

```nix
{
  description = "Python development environment";

  inputs = {
    nixpkgs.url = "github:NixOS/nixpkgs/nixos-unstable";
  };

  outputs = { self, nixpkgs }:
    let
      system = "x86_64-linux";
      pkgs = nixpkgs.legacyPackages.${system};
    in
    {
      devShells.${system}.default = pkgs.mkShell {
        packages = with pkgs; [
          python3
          python3Packages.pip
          python3Packages.virtualenv
          black
          ruff
          python3Packages.pytest
        ];

        # This runs every time you enter the shell
        shellHook = ''
          if [ ! -d ".venv" ]; then
            echo "Creating virtual environment..."
            python -m venv .venv
          fi
          source .venv/bin/activate
          echo "🐍 Python $(python --version | cut -d' ' -f2) ready"
        '';
      };
    };
}
```

The `shellHook` automatically creates and activates a virtualenv. You can install PyPI packages with pip inside it, and they stay in the project's `.venv` directory.

## Rust DevShell Example

```nix
{
  description = "Rust development environment";

  inputs = {
    nixpkgs.url = "github:NixOS/nixpkgs/nixos-unstable";
  };

  outputs = { self, nixpkgs }:
    let
      system = "x86_64-linux";
      pkgs = nixpkgs.legacyPackages.${system};
    in
    {
      devShells.${system}.default = pkgs.mkShell {
        packages = with pkgs; [
          rustc
          cargo
          rust-analyzer
          clippy
          rustfmt
          cargo-watch
        ];

        # rust-analyzer needs this to find the standard library source
        RUST_SRC_PATH = "${pkgs.rust.packages.stable.rustPlatform.rustLibSrc}";

        shellHook = ''
          echo "🦀 Rust $(rustc --version | cut -d' ' -f2) ready"
          echo "   Tools: rust-analyzer, clippy, rustfmt, cargo-watch"
        '';
      };
    };
}
```

The `RUST_SRC_PATH` environment variable tells rust-analyzer where to find the standard library source, so go-to-definition works on `std` types in your editor.

## Node.js DevShell Example

```nix
{
  description = "Node.js development environment";

  inputs = {
    nixpkgs.url = "github:NixOS/nixpkgs/nixos-unstable";
  };

  outputs = { self, nixpkgs }:
    let
      system = "x86_64-linux";
      pkgs = nixpkgs.legacyPackages.${system};
    in
    {
      devShells.${system}.default = pkgs.mkShell {
        packages = with pkgs; [
          nodejs
          nodePackages.npm
          nodePackages.typescript
          nodePackages.ts-node
          nodePackages.eslint
        ];

        shellHook = ''
          echo "🟢 Node.js $(node --version) ready"
          echo "   TypeScript, ts-node, and ESLint available"
        '';
      };
    };
}
```

To switch Node versions, replace `nodejs` with `nodejs_18`, `nodejs_20`, or `nodejs_22`.

## Activating a DevShell

Enter the environment with `nix develop`:

```
$ cd my-python-project
$ nix develop
Creating virtual environment...
🐍 Python 3.12.4 ready

$ which python
/home/user/my-python-project/.venv/bin/python

$ which black
/nix/store/abc123...-black-24.4.2/bin/black
```

What happens when you run `nix develop`:

1. Nix reads `flake.nix` and resolves all packages from the pinned nixpkgs
2. Packages are downloaded or built (only the first time — cached after that)
3. A new shell starts with all declared packages in your PATH
4. The `shellHook` script runs (setting up venvs, printing info, etc.)
5. Environment variables declared in the flake (like `RUST_SRC_PATH`) are set

When you exit the shell (type `exit` or press Ctrl-D), everything goes back to normal. The tools are no longer in your PATH.

## Automatic Activation with direnv

Typing `nix develop` every time you `cd` into a project gets old. direnv solves this — it automatically activates the DevShell when you enter the directory and deactivates it when you leave.

### Install direnv and nix-direnv

Add direnv to your shell. If you're using this project's Home Manager setup, add it to your `home.nix`:

```nix
programs.direnv = {
  enable = true;
  nix-direnv.enable = true;  # Caches the dev environment for instant activation
};
```

Or install manually:

```
$ nix profile install nixpkgs#direnv nixpkgs#nix-direnv
```

Then add the hook to your shell config. For bash (`~/.bashrc`):

```bash
eval "$(direnv hook bash)"
```

For zsh (`~/.zshrc`):

```zsh
eval "$(direnv hook zsh)"
```

### Create an .envrc file

In your project directory (next to `flake.nix`), create a file called `.envrc`:

```
use flake
```

That's it. Two words.

### Allow direnv

The first time, direnv asks you to approve the `.envrc`:

```
$ cd my-python-project
direnv: error /home/user/my-python-project/.envrc is blocked. Run `direnv allow` to approve its content

$ direnv allow
direnv: loading /home/user/my-python-project/.envrc
direnv: using flake
Creating virtual environment...
🐍 Python 3.12.4 ready
```

From now on, every time you `cd` into this directory, the DevShell activates automatically. When you `cd` out, it deactivates. No manual `nix develop` needed.

The `nix-direnv` component caches the built environment, so activation is instant after the first time (no waiting for Nix to evaluate the flake).

## Shell Hooks

The `shellHook` attribute in your DevShell runs arbitrary bash code when the environment activates. Common uses:

### Setting environment variables

```nix
shellHook = ''
  export DATABASE_URL="postgres://localhost/myapp_dev"
  export API_KEY="dev-key-for-local-testing"
  export FLASK_ENV="development"
'';
```

### Printing a welcome message

```nix
shellHook = ''
  echo ""
  echo "📦 Project: my-app"
  echo "   Run 'make dev' to start the development server"
  echo "   Run 'make test' to run the test suite"
  echo ""
'';
```

### Activating a Python virtualenv

```nix
shellHook = ''
  if [ ! -d ".venv" ]; then
    python -m venv .venv
    pip install -r requirements.txt
  fi
  source .venv/bin/activate
'';
```

### Combining multiple actions

```nix
shellHook = ''
  # Set up environment
  export NODE_ENV="development"

  # Install dependencies if needed
  if [ ! -d "node_modules" ]; then
    echo "Installing dependencies..."
    npm install
  fi

  # Print status
  echo "🟢 Ready — run 'npm start' to begin"
'';
```

You can also set environment variables directly as attributes (outside shellHook):

```nix
devShells.${system}.default = pkgs.mkShell {
  packages = [ ... ];

  # These become environment variables in the shell
  DATABASE_URL = "postgres://localhost/dev";
  RUST_SRC_PATH = "${pkgs.rust.packages.stable.rustPlatform.rustLibSrc}";

  shellHook = ''
    echo "Environment ready"
  '';
};
```

## Sharing with Your Team

The whole point of a DevShell is reproducibility. Here's how to share it:

### Commit flake.nix and flake.lock

```
$ git add flake.nix flake.lock .envrc
$ git commit -m "Add Nix development environment"
```

The `flake.lock` file pins the exact nixpkgs revision. This means every team member gets the exact same tool versions — not just "Python 3.12" but the specific patch version and build.

### What your teammates do

```
$ git clone <your-repo>
$ cd <your-repo>
$ direnv allow    # or: nix develop
```

That's it. No README section listing "install Python 3.12.4, then install black 24.4.2, then...". The flake handles everything.

### Updating tools

When you want newer package versions:

```
$ nix flake update
$ nix develop     # verify everything still works
$ git add flake.lock
$ git commit -m "Update dev environment dependencies"
```

Your teammates pull the updated `flake.lock` and automatically get the same newer versions.

### .gitignore additions

Add these to your `.gitignore` so direnv's cache doesn't get committed:

```
.direnv/
```

## What's Next

Read [06-home-manager.md](06-home-manager.md) to learn how Home Manager uses the same declarative approach to manage your entire user environment — packages, dotfiles, and all.
