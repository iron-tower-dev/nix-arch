# =============================================================================
# Rust Development Environment - Nix Flake
# =============================================================================
#
# This flake provides a reproducible Rust development environment with the
# stable toolchain and common development tools. Copy this file (and the
# accompanying .envrc) into your project directory to get started.
#
# Usage:
#   1. Copy this directory's contents into your project root
#   2. Run `nix develop` to enter the environment (or let direnv handle it)
#   3. All Rust tools (rustc, cargo, rust-analyzer, etc.) are available
#
# Customization:
#   - To add more packages, add them to the `packages` list in devShells
#   - To add system libraries your crate depends on (e.g., openssl, pkg-config),
#     add them to `buildInputs` and their headers to `nativeBuildInputs`
#   - To customize what happens when you enter the shell, edit the `shellHook`
#   - To use nightly Rust, consider using the rust-overlay input (see below)
#
# Using Nightly Rust:
#   For nightly or a specific Rust version, add the rust-overlay input:
#     inputs.rust-overlay.url = "github:oxalica/rust-overlay";
#   Then use `rust-bin.nightly.latest.default` instead of individual packages.
#   See: https://github.com/oxalica/rust-overlay
#
# =============================================================================
{
  description = "Rust development environment";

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
          # -- Rust toolchain --
          # These provide the stable Rust compiler and package manager.
          # For a specific version or nightly, use rust-overlay (see top comment).
          rustc       # Rust compiler
          cargo       # Package manager and build tool

          # -- Developer tools --
          rust-analyzer  # LSP server for IDE integration (VS Code, Neovim, etc.)
          clippy         # Linter with helpful suggestions beyond compiler warnings
          rustfmt        # Code formatter (run with `cargo fmt`)
          cargo-watch    # Auto-rebuild on file changes (`cargo watch -x check`)

          # -- Add more packages below --
          # Examples:
          #   cargo-edit      # `cargo add/rm` commands for managing dependencies
          #   cargo-expand    # Expand macros for debugging
          #   cargo-tarpaulin # Code coverage tool
          #   cargo-flamegraph # Performance profiling
          #   pkg-config      # Required for crates that link to C libraries
          #   openssl         # Common C dependency (use with pkg-config)
        ];

        # ---------------------------------------------------------------------
        # Build Inputs (for crates that link to system libraries)
        # ---------------------------------------------------------------------
        # If your project depends on C libraries (e.g., openssl-sys, libgit2-sys),
        # uncomment and add them here:
        #
        # buildInputs = with pkgs; [
        #   openssl
        # ];
        #
        # nativeBuildInputs = with pkgs; [
        #   pkg-config  # Helps cargo find system libraries
        # ];

        # ---------------------------------------------------------------------
        # Environment Variables
        # ---------------------------------------------------------------------
        # RUST_SRC_PATH is needed by rust-analyzer to provide standard library
        # completions and go-to-definition for std types.
        RUST_SRC_PATH = "${pkgs.rust.packages.stable.rustPlatform.rustLibSrc}";

        # ---------------------------------------------------------------------
        # Shell Hook
        # ---------------------------------------------------------------------
        # This script runs every time you enter the development shell.
        #
        # Customize this section to:
        #   - Set environment variables (e.g., export DATABASE_URL=...)
        #   - Run setup commands
        #   - Print project-specific information
        shellHook = ''
          echo ""
          echo "🦀 Rust development environment activated"
          echo "   rustc:          $(rustc --version)"
          echo "   cargo:          $(cargo --version)"
          echo "   rust-analyzer:  $(rust-analyzer --version 2>/dev/null || echo 'available')"
          echo ""
          echo "   Tools: clippy, rustfmt, cargo-watch"
          echo ""
          echo "   Quick start:"
          echo "     cargo init          # Create a new project in current dir"
          echo "     cargo build         # Compile the project"
          echo "     cargo watch -x check # Auto-check on file changes"
          echo ""
        '';
      };
    };
}
