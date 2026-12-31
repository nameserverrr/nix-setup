{
  imports = [
    ./modules/applications.nix
    ./modules/cal-nix.nix
    ./modules/development.nix
    ./modules/git.nix
    ./modules/hyprland
    ./modules/plasma.nix
    ./modules/shell.nix
    ./modules/terminal.nix
  ];

  home = {
    username = "cxl";
    homeDirectory = "/home/cxl";
    # Release this was first set up with. Do not bump it on upgrades.
    stateVersion = "26.11";
  };

  programs.home-manager.enable = true;
}
