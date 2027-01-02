{ pkgs, ... }:

{
  # Go, PHP, Rust and .NET are per project, see shells.nix. direnv loads them on
  # cd when the project has an .envrc with: use flake ~/nix-config#rust
  programs.direnv = {
    enable = true;
    nix-direnv.enable = true;
  };

  home.packages = with pkgs; [
    claude-code
    codex

    # C / C++
    cmake
    gcc
    gnumake
    pkg-config

    # JavaScript
    nodejs
    pnpm

    # Nix
    nil
    nixd
    nixfmt

    # Python
    python3

    # Shell
    just
    shellcheck
  ];
}
