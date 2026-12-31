{ pkgs, ... }:

{
  virtualisation = {
    libvirtd = {
      enable = true;
      qemu = {
        package = pkgs.qemu_kvm;
        swtpm.enable = true;
      };
    };

    # Pass USB devices through to VMs from virt-manager.
    spiceUSBRedirection.enable = true;
  };

  programs.virt-manager.enable = true;

  users.users.cxl.extraGroups = [ "libvirtd" ];

  environment.systemPackages = with pkgs; [
    qemu_kvm
    virt-viewer
  ];
}
