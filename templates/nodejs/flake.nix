# =============================================================================
# Node.js Development Environment - Nix Flake
# =============================================================================
#
# This flake provides a complete Node.js development environment with:
#   - Node.js LTS (Long Term Support)
#   - npm package manager
#   - TypeScript compiler and ts-node
#   - ESLint for linting
#
# Usage:
#   1. Copy this file (and .envrc) into your project directory
#   2. Run `nix develop` to enter the environment
#   3. Or use direnv for automatic activation (see .envrc)
#
# All tools are isolated to this project — nothing is installed globally.
# =============================================================================

{
  # ---------------------------------------------------------------------------
  # Description
  # ---------------------------------------------------------------------------
  # A short human-readable summary of what this flake provides.
  # This appears when running `nix flake show`.
  description = "Node.js development environment";

  # ---------------------------------------------------------------------------
  # Inputs (Dependencies)
  # ---------------------------------------------------------------------------
  # Inputs declare external dependencies for this flake.
  # nixpkgs is the main package repository — we use the unstable channel
  # for access to the latest package versions.
  #
  # To pin to a specific nixpkgs commit for reproducibility:
  #   nixpkgs.url = "github:NixOS/nixpkgs/abc123...";
  #
  # To use the stable channel instead:
  #   nixpkgs.url = "github:NixOS/nixpkgs/nixos-24.05";
  inputs = {
    nixpkgs.url = "github:NixOS/nixpkgs/nixos-unstable";
  };

  # ---------------------------------------------------------------------------
  # Outputs (What this flake provides)
  # ---------------------------------------------------------------------------
  # The outputs function receives resolved inputs and produces derivations.
  # We define a devShell for x86_64-linux — the environment you enter with
  # `nix develop`.
  outputs = { self, nixpkgs }:
    let
      system = "x86_64-linux";
      pkgs = nixpkgs.legacyPackages.${system};
    in
    {
      # -----------------------------------------------------------------------
      # Development Shell
      # -----------------------------------------------------------------------
      # This is the environment activated by `nix develop` or direnv.
      # All packages listed here will be available in your PATH.
      devShells.${system}.default = pkgs.mkShell {
        # ---------------------------------------------------------------------
        # Packages
        # ---------------------------------------------------------------------
        # Add or remove packages here to customize your environment.
        #
        # To find available packages:
        #   nix search nixpkgs <query>
        #
        # Common additions:
        #   pkgs.yarn              — Yarn package manager (alternative to npm)
        #   pkgs.pnpm              — pnpm package manager (alternative to npm)
        #   pkgs.nodePackages.prettier — Code formatter
        #   pkgs.nodePackages.nodemon  — Auto-restart on file changes
        #   pkgs.nodePackages.jest     — Testing framework
        #   pkgs.deno              — Deno runtime
        #   pkgs.bun               — Bun runtime
        #
        # To switch Node.js versions:
        #   pkgs.nodejs_18         — Node.js 18.x
        #   pkgs.nodejs_20         — Node.js 20.x (current LTS)
        #   pkgs.nodejs_22         — Node.js 22.x
        #   pkgs.nodejs            — Latest LTS (recommended)
        packages = with pkgs; [
          # -- Runtime --
          nodejs                        # Node.js LTS runtime

          # -- Package management --
          nodePackages.npm              # npm package manager

          # -- TypeScript --
          nodePackages.typescript       # TypeScript compiler (tsc)
          nodePackages.ts-node          # Run TypeScript directly without compiling

          # -- Linting --
          nodePackages.eslint           # JavaScript/TypeScript linter
        ];

        # ---------------------------------------------------------------------
        # Shell Hook
        # ---------------------------------------------------------------------
        # Commands that run every time you enter the dev shell.
        # Use this for environment setup, welcome messages, or tool checks.
        #
        # Common customizations:
        #   - Set environment variables: export API_URL="http://localhost:3000"
        #   - Auto-install dependencies: [ -d node_modules ] || npm install
        #   - Print project-specific info
        #
        # To add yarn instead of npm, replace nodePackages.npm with yarn above
        # and update the shell hook accordingly.
        shellHook = ''
          echo "🟢 Node.js development environment"
          echo "   node: $(node --version)"
          echo "   npm:  $(npm --version)"
          echo ""
          echo "   TypeScript, ts-node, and ESLint are available."
          echo "   Run 'npm init' to start a new project."
        '';
      };
    };
}
