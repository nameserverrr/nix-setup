{ config, pkgs, ... }:

let
  # The topic URL works like a password, so it is a sops secret.
  urlFile = config.sops.secrets.ntfy_url.path;

  ntfy-send = pkgs.writeShellApplication {
    name = "ntfy-send";
    runtimeInputs = [ pkgs.curl ];
    text = ''
      if [ "$#" -lt 1 ]; then
        echo "Usage: ntfy-send MESSAGE [TITLE] [PRIORITY]" >&2
        exit 1
      fi

      url="''${NTFY_URL:-}"
      if [ -z "$url" ] && [ -r ${urlFile} ]; then
        url="$(< ${urlFile})"
      fi
      if [ -z "$url" ]; then
        echo "ntfy-send: no topic URL. Add ntfy_url with the 'secrets' alias, then rebuild" >&2
        exit 1
      fi

      curl --fail --silent --show-error --retry 2 --max-time 20 \
        -H "Title: ''${2:-NixOS Alert}" \
        -H "Priority: ''${3:-default}" \
        --data-raw "$1" \
        "$url"
    '';
  };

  notifyOnFailure = {
    onFailure = [ "notify-failure@%n.service" ];
  };
in
{
  environment.systemPackages = [ ntfy-send ];

  systemd.services = {
    # Does nothing until the URL is filled in.
    "notify-failure@" = {
      description = "Send an ntfy alert about %i";
      unitConfig.ConditionFileNotEmpty = urlFile;
      serviceConfig = {
        Type = "oneshot";
        ExecStart = "${ntfy-send}/bin/ntfy-send \"%i failed on %H\" \"Service failed\" high";
      };
    };

    docker = notifyOnFailure;
    docker-network-hosting = notifyOnFailure;
    libvirtd = notifyOnFailure;
    nix-gc = notifyOnFailure;
    smartd = notifyOnFailure;
  };
}
