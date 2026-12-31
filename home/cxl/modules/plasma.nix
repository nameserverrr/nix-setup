# KDE Plasma settings. Anything not listed here can still be changed in System
# Settings. Things that are listed go back to these values at the next login.
{ pkgs, ... }:

let
  wallpaper = name: "${pkgs.kdePackages.plasma-workspace-wallpapers}/share/wallpapers/${name}";
in
{
  programs.plasma = {
    enable = true;

    workspace = {
      colorScheme = "BreezeDark";
      iconTheme = "breeze";

      # One for each screen, main screen first.
      wallpaper = [
        (wallpaper "ColdRipple")
        (wallpaper "Mountain")
        (wallpaper "Mountain")
      ];
    };

    # In minutes.
    kscreenlocker = {
      autoLock = true;
      timeout = 30;
      passwordRequiredDelay = 0;
    };

    # In seconds.
    powerdevil.AC = {
      dimDisplay = {
        enable = true;
        idleTimeout = 900;
      };
      turnOffDisplay.idleTimeout = 1800;
      autoSuspend = {
        action = "sleep";
        idleTimeout = 1800;
      };
    };
  };
}
