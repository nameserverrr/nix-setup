{ pkgs, ... }:

{
  environment.systemPackages = with pkgs; [
    # Existing applications
    kdePackages.kate
    firefox
    git
    wget
    curl
    pciutils
    usbutils
    htop

    # Desktop applications
    discord
    zed-editor
    spotify

    # JavaScript / Node.js
    nodejs
    pnpm

    # Rust
    rustc
    cargo
    rustfmt
    clippy

    # C# / .NET
    dotnet-sdk

    # PHP
    php
    phpPackages.composer

    # Go
    go
    gopls
    gotools

    # Network testing
    ookla-speedtest

    # General development
    gcc
    gnumake
    cmake
    pkg-config
  ];

  programs.firefox.enable = true;
}
