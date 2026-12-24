{ lib, ... }:

{
  imports = [
    ./locale.nix
    ./nix.nix
  ];

  nixpkgs.config.allowUnfreePredicate =
    pkg:
    builtins.elem (lib.getName pkg) [
      "steam"
      "steam-unwrapped"
      "vscode"
      "discord"
      "discord-unwrapped"
      "spotify"
      "ookla-speedtest"
    ];

  system.stateVersion = "26.11";
}
