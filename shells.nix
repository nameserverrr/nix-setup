# Toolchains per project. In a project: echo 'use flake ~/nix-config#rust' > .envrc
# and then `direnv allow`. For a one-off: nix develop ~/nix-config#go
{ pkgs }:

{
  dotnet = pkgs.mkShell {
    packages = [ pkgs.dotnet-sdk ];
  };

  go = pkgs.mkShell {
    packages = with pkgs; [
      go
      gopls
      gotools
    ];
  };

  # Matches the Paymenter Dockerfile: PHP 8.3 with redis, Node 24.
  php =
    let
      php = pkgs.php83.withExtensions ({ enabled, all }: enabled ++ [ all.redis ]);
    in
    pkgs.mkShell {
      packages = [
        php
        php.packages.composer
        pkgs.nodejs_24
      ];
    };

  rust = pkgs.mkShell {
    packages = with pkgs; [
      cargo
      clippy
      cmake
      pkg-config
      rust-analyzer
      rustc
      rustfmt
    ];

    # Lets rust-analyzer find the standard library.
    RUST_SRC_PATH = pkgs.rustPlatform.rustLibSrc;
  };
}
