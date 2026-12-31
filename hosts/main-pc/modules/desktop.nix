{
  services = {
    xserver = {
      enable = true;
      xkb.layout = "gb";
    };

    displayManager.sddm.enable = true;
    desktopManager.plasma6.enable = true;
  };

  console.keyMap = "uk";

  programs.firefox.enable = true;
}
