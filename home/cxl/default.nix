{
  imports = [
    ./modules/shell
    ./modules/terminal
    ./modules/git
    ./modules/editors
    ./modules/desktop
    ./modules/applications
    ./modules/development
  ];

  home.username = "cxl";
  home.homeDirectory = "/home/cxl";

  home.stateVersion = "26.11";

  programs.home-manager.enable = true;
}
