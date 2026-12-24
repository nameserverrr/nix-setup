{
  imports = [
    ./hardware-configuration.nix

    ./modules/boot
    ./modules/hardware
    ./modules/audio
    ./modules/desktop
    ./modules/networking
    ./modules/virtualisation
    ./modules/containers
    ./modules/storage
    ./modules/services
    ./modules/maintenance
    ./modules/users
    ./modules/applications
    ./modules/system
  ];
}
