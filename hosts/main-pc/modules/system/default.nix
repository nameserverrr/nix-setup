{
  imports = [
    ./locale.nix
    ./nix.nix
  ];

  nixpkgs.config.allowUnfree = true;

  system.stateVersion = "26.11";
}
