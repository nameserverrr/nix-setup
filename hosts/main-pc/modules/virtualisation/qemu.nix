
{ pkgs, ... }:

{
  environment.systemPackages = with pkgs; [
    qemu_kvm
    virt-viewer
    spice-gtk
    spice-protocol
  ];
}
