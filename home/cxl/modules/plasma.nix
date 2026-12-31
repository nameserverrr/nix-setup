# KDE Plasma settings. Anything not listed here can still be changed in System
# Settings. Things that are listed go back to these values at the next login.
{ pkgs, ... }:

let
  wallpaper = name: "${pkgs.kdePackages.plasma-workspace-wallpapers}/share/wallpapers/${name}";
in
{
  home.packages = [ pkgs.papirus-icon-theme ];

  programs.plasma = {
    enable = true;

    workspace = {
      colorScheme = "BreezeDark";
      iconTheme = "Papirus-Dark";

      # One for each screen, main screen first.
      wallpaper = [
        (wallpaper "ColdRipple")
        (wallpaper "Mountain")
        (wallpaper "Mountain")
      ];
    };

    # Changing anything here rebuilds both panels from scratch.
    panels = [
      # Slim bar along the top of the main screen: menu, tray and clock.
      {
        location = "top";
        screen = 0;
        height = 28;
        floating = false;
        opacity = "translucent";
        widgets = [
          "org.kde.plasma.kickoff"
          "org.kde.plasma.panelspacer"
          "org.kde.plasma.systemtray"
          {
            digitalClock = {
              date = {
                enable = true;
                format = "shortDate";
                position = "besideTime";
              };
              time.format = "24h";
            };
          }
        ];
      }

      # The dock. It slides away when a window needs the space.
      {
        location = "bottom";
        screen = 0;
        height = 60;
        alignment = "center";
        lengthMode = "fit";
        hiding = "dodgewindows";
        floating = true;
        opacity = "translucent";
        widgets = [
          {
            iconTasks = {
              launchers = map (app: "applications:${app}.desktop") [
                "org.kde.dolphin"
                "firefox"
                "org.kde.konsole"
                "dev.zed.Zed"
                "discord"
                "spotify"
                "com.obsproject.Studio"
                "systemsettings"
              ];
              appearance = {
                fill = false;
                iconSpacing = "medium";
              };
            };
          }
        ];
      }
    ];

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
