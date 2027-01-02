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

  programs = {
    firefox.enable = true;

    # A second session on the login screen, next to Plasma.
    # Its look and keys are in home/cxl/modules/hyprland.
    hyprland.enable = false;
    hyprlock.enable = false;
  };
}
