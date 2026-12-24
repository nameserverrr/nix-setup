{
  virtualisation.docker = {
    enable = true;
    enableOnBoot = true;
  };

  users.users.cxl.extraGroups = [ "docker" ];
}
