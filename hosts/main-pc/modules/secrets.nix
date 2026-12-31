# Secrets are encrypted in secrets/main-pc.yaml and decrypted to /run/secrets
# at boot. Edit them with the `secrets` alias.
{ pkgs, ... }:

{
  sops = {
    defaultSopsFile = ../../../secrets/main-pc.yaml;

    # The only thing a reinstall needs that is not in this repo. Back it up.
    age = {
      keyFile = "/home/cxl/.config/sops/age/keys.txt";
      sshKeyPaths = [ ];
    };
    gnupg.sshKeyPaths = [ ];

    secrets.ntfy_url = {
      group = "wheel";
      mode = "0440";
    };
  };

  environment.systemPackages = with pkgs; [
    age
    sops
  ];
}
