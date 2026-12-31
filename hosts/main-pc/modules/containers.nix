{ config, ... }:

let
  docker = config.virtualisation.docker.package;
in
{
  virtualisation.docker = {
    enable = true;
    enableOnBoot = true;
  };

  # WARNING: the docker group is equivalent to passwordless root.
  # Kept on purpose so `docker` works without sudo.
  users.users.cxl.extraGroups = [ "docker" ];

  # The shared "hosting" bridge. An existing network is left untouched.
  systemd.services.docker-network-hosting = {
    description = "Create the hosting Docker network";
    after = [ "docker.service" ];
    requires = [ "docker.service" ];
    wantedBy = [ "multi-user.target" ];

    path = [ docker ];
    serviceConfig = {
      Type = "oneshot";
      RemainAfterExit = true;
    };

    script = ''
      if ! docker network inspect hosting >/dev/null 2>&1; then
        docker network create \
          --driver bridge \
          --subnet 172.20.0.0/16 \
          --gateway 172.20.0.1 \
          hosting
      fi
    '';
  };
}
