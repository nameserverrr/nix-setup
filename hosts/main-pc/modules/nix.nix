{ lib, ... }:

{
  nix.settings = {
    experimental-features = [
      "nix-command"
      "flakes"
    ];
    warn-dirty = false;
  };

  # Unfree packages have to be listed here by name. cal-nixinst adds its own.
  nixpkgs.config.allowUnfreePredicate =
    pkg:
    builtins.elem (lib.getName pkg) (
      (lib.importJSON ../../../home/cxl/packages.json).unfree
      ++ [
        "claude-code"
        "discord"
        "discord-unwrapped"
        "ookla-speedtest"
        "spotify"
      ]
    );
}
