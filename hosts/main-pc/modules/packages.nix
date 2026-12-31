# Base tools for every user, root included. Personal apps live in home/cxl.
{ pkgs, ... }:

{
  environment.systemPackages = with pkgs; [
    curl
    git
    htop
    pciutils
    smartmontools
    usbutils
    wget
  ];
}
