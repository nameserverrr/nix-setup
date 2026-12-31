{
  # Also turns on AMD microcode updates, see hardware-configuration.nix.
  hardware.enableRedistributableFirmware = true;

  # Warn about failing disks before they fail.
  services.smartd.enable = true;

  # Compressed swap in RAM, there is no swap partition.
  zramSwap.enable = true;
}
