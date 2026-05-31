# =============================================================================
# Python Development Environment - Nix Flake
# =============================================================================
#
# This flake provides a reproducible Python development environment with
# common tools pre-configured. Copy this file (and the accompanying .envrc)
# into your project directory to get started.
#
# Usage:
#   1. Copy this directory's contents into your project root
#   2. Run `nix develop` to enter the environment (or let direnv handle it)
#   3. The shell hook will automatically create a .venv for you
#
# Customization:
#   - To change the Python version, replace `python3` with a specific version
#     like `python311` or `python312` (see "Changing Python version" below)
#   - To add more packages, add them to the `packages` list in devShells
#   - To add Python libraries available in nixpkgs, use `python3Packages.<name>`
#   - To customize what happens when you enter the shell, edit the `shellHook`
#
# =============================================================================
{
  description = "Python development environment";

  # ---------------------------------------------------------------------------
  # Inputs: where packages come from
  # ---------------------------------------------------------------------------
  # nixpkgs is the main package repository. We use the unstable channel for
  # the latest package versions. You can pin to a stable release like
  # "github:NixOS/nixpkgs/nixos-24.05" if you prefer stability over freshness.
  inputs = {
    nixpkgs.url = "github:NixOS/nixpkgs/nixos-unstable";
  };

  # ---------------------------------------------------------------------------
  # Outputs: what this flake provides
  # ---------------------------------------------------------------------------
  outputs = { self, nixpkgs }:
    let
      # Target system architecture. Change to "aarch64-linux" for ARM Linux,
      # or "x86_64-darwin" / "aarch64-darwin" for macOS.
      system = "x86_64-linux";

      # Import the package set for our target system
      pkgs = nixpkgs.legacyPackages.${system};
    in
    {
      # -----------------------------------------------------------------------
      # Development Shell
      # -----------------------------------------------------------------------
      # This is what `nix develop` activates. It puts all listed packages
      # into your PATH and runs the shellHook when you enter.
      devShells.${system}.default = pkgs.mkShell {
        # ---------------------------------------------------------------------
        # Packages available in the development environment
        # ---------------------------------------------------------------------
        # Add or remove packages here. Search for available packages at:
        #   https://search.nixos.org/packages
        # Or from the command line:
        #   nix search nixpkgs <query>
        packages = with pkgs; [
          # -- Python interpreter --
          # Changing Python version:
          #   Replace `python3` with a specific version, e.g.:
          #   - python311  (Python 3.11)
          #   - python312  (Python 3.12)
          #   - python313  (Python 3.13)
          python3

          # -- Package management --
          # pip and virtualenv let you install PyPI packages inside the .venv
          python3Packages.pip
          python3Packages.virtualenv

          # -- Code formatting and linting --
          black       # Opinionated code formatter
          ruff        # Fast Python linter and formatter (replaces flake8, isort)

          # -- Testing --
          python3Packages.pytest  # Test framework

          # -- Add more packages below --
          # Examples:
          #   python3Packages.requests    # HTTP library
          #   python3Packages.flask       # Web framework
          #   python3Packages.numpy       # Numerical computing
          #   python3Packages.sqlalchemy  # Database ORM
          #   poetry                      # Dependency management (alternative to pip)
          #   pre-commit                  # Git hook framework
        ];

        # ---------------------------------------------------------------------
        # Shell Hook
        # ---------------------------------------------------------------------
        # This script runs every time you enter the development shell.
        # It creates a Python virtual environment so you can install PyPI
        # packages with pip without affecting your system.
        #
        # Customize this section to:
        #   - Set environment variables (e.g., export DATABASE_URL=...)
        #   - Run setup commands (e.g., pip install -e .)
        #   - Print project-specific information
        shellHook = ''
          # Create a virtual environment if one doesn't exist yet
          if [ ! -d ".venv" ]; then
            echo "Creating Python virtual environment in .venv..."
            python -m venv .venv
          fi

          # Activate the virtual environment
          source .venv/bin/activate

          # Print environment info
          echo ""
          echo "🐍 Python development environment activated"
          echo "   Python:     $(python --version)"
          echo "   Virtualenv: .venv (active)"
          echo ""
          echo "   Tools: black, ruff, pytest"
          echo "   Install deps: pip install -r requirements.txt"
          echo ""
        '';
      };
    };
}
