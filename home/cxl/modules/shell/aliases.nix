{
  programs.zsh.shellAliases = {
    rebuild = "sudo nixos-rebuild switch --flake ~/nix-config#main-pc";
    build = "sudo nixos-rebuild build --flake ~/nix-config#main-pc";
    update = "nix flake update ~/nix-config";
    check = "nix flake check ~/nix-config";

    ll = "ls -lah";
    la = "ls -A";
    vms = "virsh list --all";
    dps = "docker ps";
    dpa = "docker ps -a";
    dimg = "docker images";
    dnet = "docker network ls";
    croot = "cd ~/nix-config";
  };
}
