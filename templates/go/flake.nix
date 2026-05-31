# =============================================================================
# Go Development Environment - Nix Flake
# =============================================================================
#
# This flake provides a complete Go development environment with:
#   - Go compiler
#   - gopls (Go language server for editor integration)
#   - golangci-lint (comprehensive linter)
#   - delve (debugger)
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
  description = "Go development environment";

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
        #   pkgs.gotools           — Additional Go tools (goimports, etc.)
        #   pkgs.go-mockery        — Mock generation for testing
        #   pkgs.protobuf          — Protocol Buffers compiler
        #   pkgs.protoc-gen-go     — Go protobuf code generator
        #   pkgs.air               — Live reload for Go apps
        #   pkgs.sqlc              — Type-safe SQL code generator
        #   pkgs.goreleaser        — Release automation
        #
        # To switch Go versions:
        #   pkgs.go                — Latest stable (recommended)
        #   pkgs.go_1_21           — Go 1.21.x
        #   pkgs.go_1_22           — Go 1.22.x
        #   pkgs.go_1_23           — Go 1.23.x
        packages = with pkgs; [
          # -- Compiler --
          go                            # Go compiler and standard library

          # -- Language server --
          gopls                         # Official Go language server (LSP)

          # -- Linting --
          golangci-lint                 # Meta-linter (runs multiple linters)

          # -- Debugging --
          delve                         # Go debugger (dlv)
        ];

        # ---------------------------------------------------------------------
        # Shell Hook
        # ---------------------------------------------------------------------
        # Commands that run every time you enter the dev shell.
        # Use this for environment setup, welcome messages, or tool checks.
        #
        # GOPATH is set to a local directory so Go modules and build cache
        # stay within the project. This avoids polluting ~/go with
        # project-specific artifacts.
        #
        # Common customizations:
        #   - Set CGO flags: export CGO_ENABLED=0
        #   - Add private module paths: export GOPRIVATE="github.com/myorg/*"
        #   - Run go mod download on entry
        shellHook = ''
          export GOPATH="$(pwd)/.go"
          export PATH="$GOPATH/bin:$PATH"
          echo "🔵 Go development environment"
          echo "   go:   $(go version | awk '{print $3}')"
          echo "   GOPATH: $GOPATH"
          echo ""
          echo "   gopls, golangci-lint, and delve are available."
          echo "   Run 'go mod init <module>' to start a new project."
        '';
      };
    };
}
