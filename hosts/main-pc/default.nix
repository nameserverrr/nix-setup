{
  imports = [
    ./hardware-configuration.nix

    ./modules/audio.nix
    ./modules/boot.nix
    ./modules/containers.nix
    ./modules/desktop.nix
    ./modules/hardware.nix
    ./modules/locale.nix
    ./modules/maintenance.nix
    ./modules/networking.nix
    ./modules/nix.nix
    ./modules/notifications.nix
    ./modules/packages.nix
    ./modules/secrets.nix
    ./modules/users.nix
    ./modules/virtualisation.nix
  ];

  # Release this machine was installed with. Do not bump it on upgrades.
  system.stateVersion = "26.11";
}
