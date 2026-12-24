{
  imports = [ ./shell.nix ];
  users.users.cxl = {
    isNormalUser = true;
    description = "Callum Collins";

    extraGroups = [
      "networkmanager"
      "wheel"
      "libvirtd"
      "docker"
    ];
  };
}
