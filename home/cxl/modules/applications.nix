{ pkgs, ... }:

{
  programs.obs-studio.enable = true;

  home.packages = with pkgs; [
    discord
    ookla-speedtest
    spotify
    wl-clipboard
    zed-editor
  ];
}
