{ config, ... }:

{
  programs = {
    zsh = {
      enable = true;

      enableCompletion = true;
      autosuggestion.enable = true;
      syntaxHighlighting.enable = true;

      history = {
        size = 100000;
        save = 100000;
        path = "${config.home.homeDirectory}/.zsh_history";
        ignoreDups = true;
        ignoreSpace = true;
        share = true;
      };

      initContent = ''
        bindkey -e
        setopt AUTO_CD
        setopt INTERACTIVE_COMMENTS
      '';

      shellAliases = {
        # NixOS. Order for risky changes: build, try, rebuild.
        build = "nixos-rebuild build --flake ~/nix-config#main-pc";
        try = "sudo nixos-rebuild test --flake ~/nix-config#main-pc";
        rebuild = "sudo nixos-rebuild switch --flake ~/nix-config#main-pc";
        update = "nix flake update --flake ~/nix-config";
        check = "nix flake check ~/nix-config";
        croot = "cd ~/nix-config";
        secrets = "sops ~/nix-config/secrets/main-pc.yaml";

        ll = "ls -lah";
        la = "ls -A";

        vms = "virsh --connect qemu:///system list --all";
        dps = "docker ps";
        dpa = "docker ps -a";
        dimg = "docker images";
        dnet = "docker network ls";
      };
    };

    # Ctrl+R history search and Ctrl+T file search.
    fzf.enable = true;

    # `z name` jumps to a directory you have visited before.
    zoxide.enable = true;
  };
}
