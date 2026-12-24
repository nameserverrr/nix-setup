{ pkgs, ... }:

{
  home.packages = with pkgs; [
    gcc
    gnumake
    cmake
    pkg-config
    python3
    nodejs
    nixd
    nil
    nixfmt
    shellcheck
    just
  ];
}
