# Hyprland session. Everything here is started by hypr-session, which only runs
# inside Hyprland, so nothing leaks into Plasma.
{
  lib,
  pkgs,
  hyprland-dock,
  ...
}:

let
  # macOS-style pointers, with plain double arrows for resizing.
  cursors = pkgs.runCommand "whitesur-cursors-double-arrows" { } ''
    mkdir -p $out/share/icons
    cp -r ${pkgs.whitesur-cursors}/share/icons/WhiteSur-cursors $out/share/icons/
    chmod -R u+w $out
    cd $out/share/icons/WhiteSur-cursors/cursors
    use() {
      local shape="$1"
      shift
      cp -L "$shape" "$shape.new"
      for name in "$@"; do
        rm -f "$name"
        cp "$shape.new" "$name"
      done
      rm "$shape.new"
    }
    use size_hor left_side right_side w-resize e-resize ew-resize
    use size_ver top_side bottom_side n-resize s-resize ns-resize
    use size_fdiag top_left_corner bottom_right_corner nw-resize se-resize nwse-resize
    use size_bdiag top_right_corner bottom_left_corner ne-resize sw-resize nesw-resize
  '';

  # Title bars. The patch reports when a dragged window is dropped, which
  # window_dropped in hyprland.lua uses to snap it.
  hyprbars = pkgs.hyprlandPlugins.hyprbars.overrideAttrs (old: {
    postPatch = (old.postPatch or "") + ''
      # A drag has to end even when dropped over the top bar or dock.
      substituteInPlace barDeco.cpp --replace-fail \
        'e) {
          if (!inputIsValid())
              return;

          if (e.state' \
        'e) {
          if (!(m_bDraggingThis && e.state != WL_POINTER_BUTTON_STATE_PRESSED) && !inputIsValid())
              return;

          if (e.state'
      substituteInPlace barDeco.cpp --replace-fail \
        'LOG(Log::DEBUG, "[hyprbars] Dragging ended on {:x}", (uintptr_t)m_pWindow.lock().get());' \
        'Config::Supplementary::executor()->spawn("hyprctl eval \"window_dropped()\"");'
    '';
  });

  # Liquid glass. Each release is made for one Hyprland version. If they stop
  # matching, it turns itself off and the plain blur is used instead.
  hyprglass = pkgs.hyprlandPlugins.mkHyprlandPlugin rec {
    pluginName = "hyprglass";
    version = "1.3.0";
    src = pkgs.fetchFromGitHub {
      owner = "hyprnux";
      repo = "hyprglass";
      tag = "v${version}";
      hash = "sha256-io8Tm/A4i+tY7ayospLF2LNRbu+k1BP/E/YE76xaXEs=";
    };
    nativeBuildInputs = [ pkgs.wayland-scanner ];
    makeFlags = [ "HYPRGLASS_VERSION=${version}" ];
    installPhase = "install -D hyprglass.so $out/lib/libhyprglass.so";
    meta.description = "Liquid glass effect for Hyprland";
  };

  dockConfig = pkgs.writeText "dock.json" (
    builtins.toJSON {
      iconSize = 46;
      magnification = 1.7;
      magnificationRadius = 95;
      margin = 8;
      backgroundOpacity = 0.05;
      position = "bottom";
      fullLength = false;
      reserveSpace = true;
      autoHide = false;
      clickAction = "focus-or-launch";
      pinned = [
        "launchpad"
        "org.kde.dolphin"
        "firefox"
        "org.kde.konsole"
        "dev.zed.Zed"
        "discord"
        "spotify"
        "com.obsproject.Studio"
        "systemsettings"
      ];
    }
  );

  # The dock itself runs without the KDE theme, but the apps it opens need it.
  # The patch adds the wave, lift and bounce.
  dockSource = pkgs.runCommand "hyprland-dock-source" { } ''
    cp -r ${hyprland-dock} $out
    chmod -R u+w $out
    substituteInPlace $out/components/DockItem.qml --replace-fail \
      'entry.execute()' \
      'Quickshell.execDetached({ command: entry.command, workingDirectory: entry.workingDirectory, environment: { QT_QPA_PLATFORMTHEME: "kde", QS_ICON_THEME: null } })'
    # Activating an app that already has focus would leave it behind others.
    substituteInPlace $out/components/DockItem.qml --replace-fail \
      'runningToplevel.activate()' \
      'runningToplevel.activate(); Quickshell.execDetached(["hyprctl", "dispatch", "hl.dsp.window.bring_to_top()"])'
    patch -d $out -p1 < ${./dock-animations.patch}
  '';

  # The dock saves pins and order to its config, so that file has to be a
  # normal one. The settings above are only the starting point.
  dock = pkgs.writeShellApplication {
    name = "hyprland-dock";
    runtimeInputs = [ pkgs.quickshell ];
    text = ''
      config="''${XDG_CONFIG_HOME:-$HOME/.config}/hyprland-dock/dock.json"
      if [ ! -e "$config" ]; then
        install -D -m 644 ${dockConfig} "$config"
      fi
      export HYPRLAND_DOCK_CONFIG="$config" QS_ICON_THEME=WhiteSur-dark
      unset QT_QPA_PLATFORMTHEME
      exec qs --no-duplicate --path ${dockSource} "$@"
    '';
  };

  launchpad = pkgs.writeShellApplication {
    name = "hypr-launchpad";
    runtimeInputs = [ pkgs.rofi ];
    # Opening it again closes it, whichever menu is up.
    text = ''
      pidfile="$XDG_RUNTIME_DIR/rofi.pid"
      if pid="$(cat "$pidfile" 2>/dev/null)" && grep -qs rofi "/proc/$pid/comm"; then
        kill "$pid"
        exit 0
      fi
      exec rofi -show drun -theme ${./launchpad.rasi}
    '';
  };

  power = pkgs.writeShellApplication {
    name = "hypr-power";
    runtimeInputs = [ pkgs.rofi ];
    text = ''
      choice="$(printf 'Lock\nSleep\nLog out\nRestart\nShut down\n' | rofi -dmenu -i -p Power -l 5)" || exit 0
      case "$choice" in
        Lock) loginctl lock-session ;;
        Sleep) systemctl suspend ;;
        "Log out") hyprctl dispatch 'hl.dsp.exit()' ;;
        Restart) systemctl reboot ;;
        "Shut down") systemctl poweroff ;;
      esac
    '';
  };

  clipboard = pkgs.writeShellApplication {
    name = "hypr-clipboard";
    runtimeInputs = with pkgs; [
      cliphist
      rofi
      wl-clipboard
    ];
    text = ''
      item="$(cliphist list | rofi -dmenu -i -p Clipboard)" || exit 0
      printf '%s' "$item" | cliphist decode | wl-copy
    '';
  };

  # hypr-screenshot [area]: copies to the clipboard and saves to ~/Pictures.
  screenshot = pkgs.writeShellApplication {
    name = "hypr-screenshot";
    runtimeInputs = with pkgs; [
      grim
      libnotify
      slurp
      wl-clipboard
    ];
    text = ''
      dir="$HOME/Pictures/Screenshots"
      mkdir -p "$dir"
      file="$dir/$(date +%Y-%m-%d_%H-%M-%S).png"
      if [ "''${1:-}" = area ]; then
        region="$(slurp)" || exit 0
        grim -g "$region" "$file"
      else
        grim "$file"
      fi
      wl-copy --type image/png < "$file"
      notify-send --icon "$file" "Screenshot copied" "$file"
    '';
  };

  makoConfig = pkgs.writeText "mako.conf" ''
    font=Inter 11
    background-color=#14171ce6
    text-color=#f5f5f5
    border-color=#ffffff2e
    border-size=1
    border-radius=12
    padding=14
    margin=10
    width=360
    icons=1
    max-icon-size=48
    default-timeout=6000

    [urgency=critical]
    border-color=#ff6b6b
    default-timeout=0
  '';

  wallpapers = "${pkgs.kdePackages.plasma-workspace-wallpapers}/share/wallpapers";

  session = pkgs.writeShellApplication {
    name = "hypr-session";
    runtimeInputs = with pkgs; [
      cliphist
      dock
      hypridle
      mako
      swaybg
      waybar
      wl-clipboard
    ];
    text = ''
      # The largest dark picture of a KDE wallpaper, or the largest light one.
      picture() {
        local dir="${wallpapers}/$1/contents"
        [ -d "$dir/images_dark" ] && dir="$dir/images_dark" || dir="$dir/images"
        find "$dir" -type f -size +0 -printf '%s %p\n' | sort -n | tail -n 1 | cut -d' ' -f2-
      }

      swaybg --mode fill --image "$(picture Mountain)" \
        --output DP-4 --mode fill --image "$(picture ColdRipple)" &
      waybar &
      hyprland-dock &

      # HYPR_TEST skips what would act on the real session when nested.
      if [ -z "''${HYPR_TEST:-}" ]; then
        mako --config ${makoConfig} &
        hypridle &
        wl-paste --watch cliphist store &
        ${pkgs.hyprpolkitagent}/libexec/hyprpolkitagent &
      fi
      wait
    '';
  };
in
{
  wayland.windowManager.hyprland = {
    enable = true;
    configType = "lua";
    # Installed by NixOS, see hosts/main-pc/modules/desktop.nix.
    package = null;
    portalPackage = null;
    extraConfig = ''
      hl.plugin.load("${hyprbars}/lib/libhyprbars.so")
      hl.plugin.load("${hyprglass}/lib/libhyprglass.so")
    ''
    + builtins.readFile ./hyprland.lua;
  };

  programs.waybar = {
    enable = true;
    style = ./waybar.css;
    settings.main = {
      layer = "top";
      position = "top";
      height = 36;
      margin-top = 8;
      margin-left = 12;
      margin-right = 12;
      modules-left = [
        "custom/launchpad"
        "hyprland/workspaces"
      ];
      modules-center = [ "clock" ];
      modules-right = [ "group/status" ];

      "group/status" = {
        orientation = "inherit";
        modules = [
          "tray"
          "network"
          "pulseaudio"
          "custom/power"
        ];
      };
      "custom/launchpad" = {
        format = "󰀻";
        tooltip = false;
        on-click = "hypr-launchpad";
      };

      "hyprland/workspaces" = {
        format = "{name}";
        ignore-workspaces = [ "^desktop-" ];
      };
      clock = {
        format = "{:%a %d %b  %H:%M}";
        tooltip-format = "<tt>{calendar}</tt>";
      };
      tray = {
        icon-size = 16;
        spacing = 10;
      };
      network = {
        format-ethernet = "󰈀";
        format-wifi = "󰖩";
        format-disconnected = "󰖪";
        tooltip-format = "{ifname}: {ipaddr}";
      };
      pulseaudio = {
        format = "{icon} {volume}%";
        format-muted = "󰝟";
        format-icons.default = [
          "󰕿"
          "󰖀"
          "󰕾"
        ];
        on-click = "pavucontrol";
      };
      "custom/power" = {
        format = "󰐥";
        tooltip = false;
        on-click = "hypr-power";
      };
    };
  };

  programs.rofi = {
    enable = true;
    theme = ./rofi.rasi;
    settings = {
      show-icons = true;
      icon-theme = "WhiteSur-dark";
      display-drun = "Search";
      drun-display-format = "{name}";
      # Open things with one click instead of two.
      hover-select = true;
      me-select-entry = "";
      me-accept-entry = "MousePrimary";
    };
  };

  xdg = {
    configFile = {
      "hypr/hyprlock.conf".text = ''
        general {
          hide_cursor = true
        }

        background {
          path = screenshot
          blur_passes = 3
          blur_size = 8
          brightness = 0.6
        }

        label {
          text = $TIME
          font_size = 90
          font_family = Inter
          color = rgba(245, 245, 245, 1.0)
          position = 0, 160
          halign = center
          valign = center
        }

        input-field {
          size = 280, 48
          rounding = 24
          outline_thickness = 1
          outer_color = rgba(255, 255, 255, 0.2)
          inner_color = rgba(20, 23, 28, 0.7)
          font_color = rgba(245, 245, 245, 1.0)
          placeholder_text = Password
          fade_on_empty = false
          position = 0, -60
          halign = center
          valign = center
        }
      '';

      # Same times as Plasma: lock, screens off and sleep after 30 minutes.
      "hypr/hypridle.conf".text = ''
        general {
          lock_cmd = pidof hyprlock || hyprlock
          before_sleep_cmd = loginctl lock-session
          after_sleep_cmd = hyprctl dispatch 'hl.dsp.dpms({ action = "on" })'
        }

        listener {
          timeout = 1780
          on-timeout = loginctl lock-session
        }

        listener {
          timeout = 1800
          on-timeout = systemctl suspend
        }
      '';
    };

    # Tools nobody opens from a menu. This hides them in Plasma's menu too.
    dataFile =
      lib.genAttrs
        (map (app: "applications/${app}.desktop") [
          "org.kde.akonadiconsole"
          "org.kde.akonadiimportwizard"
          "org.kde.drkonqi.coredump.gui"
          "org.kde.ktnef"
          "org.kde.kwalletmanager"
          "kwalletmanager5-kwalletd"
          "org.kde.qrca"
          "remote-viewer"
          "rofi"
          "rofi-theme-selector"
          "xterm"
        ])
        (_: {
          text = ''
            [Desktop Entry]
            Type=Application
            Name=Hidden
            NoDisplay=true
          '';
        });

    # Lets the dock show Launchpad as an app. Hidden from the app lists.
    desktopEntries.launchpad = {
      name = "Launchpad";
      exec = "hypr-launchpad";
      icon = "view-app-grid";
      noDisplay = true;
    };
  };

  fonts.fontconfig.enable = true;

  home.packages = [
    clipboard
    dock
    launchpad
    cursors
    pkgs.inter
    pkgs.nerd-fonts.symbols-only
    pkgs.pavucontrol
    pkgs.playerctl
    pkgs.whitesur-icon-theme
    power
    screenshot
    session
  ];
}
