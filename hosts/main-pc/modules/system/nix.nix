{ ... }:

{
  nix.settings = {
    experimental-features = [
      "nix-command"
      "flakes"
    ];

    auto-optimise-store = true;

    max-jobs = "auto";
    cores = 0;

    warn-dirty = false;
  };
}
