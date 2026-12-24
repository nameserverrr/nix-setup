{ pkgs, ... }:

{
  environment.systemPackages = with pkgs; [
    spice-gtk
    spice-protocol
    virt-viewer
  ];
}
