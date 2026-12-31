# Minimal live USB. It logs in automatically and carries a copy of this repo
# in /etc/nix-config. It never partitions or formats anything by itself.
{
  modulesPath,
  pkgs,
  self,
  ...
}:

{
  imports = [ (modulesPath + "/installer/cd-dvd/installation-cd-minimal.nix") ];

  nixpkgs.hostPlatform = "x86_64-linux";

  networking.hostName = "nixos-installer";
  console.keyMap = "uk";

  nix.settings.experimental-features = [
    "nix-command"
    "flakes"
  ];

  environment = {
    systemPackages = [ pkgs.git ];
    etc."nix-config".source = self;
  };
}
