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

  home = {
    username = "cxl";
    homeDirectory = "/home/cxl";
    stateVersion = "26.11";
  };

  programs.home-manager.enable = true;
}
