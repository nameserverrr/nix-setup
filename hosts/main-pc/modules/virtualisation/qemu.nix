{ pkgs, ... }:

{
  environment.systemPackages = with pkgs; [
    qemu_kvm
    virt-manager
    virt-viewer
    spice-gtk
    spice-protocol
    swtpm
  ];
}
