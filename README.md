# NixOS Main PC

## Hardware
- AMD Ryzen 5 9600X
- G.Skill Flare X5 DDR5
- Samsung 850 EVO SSD
- x86_64-linux

## System
- NixOS Unstable
- Nix Flakes
- KDE Plasma 6
- SDDM
- systemd-boot
- PipeWire

## Virtualisation
- QEMU/KVM
- libvirt
- OVMF
- SPICE
- swtpm
- virt-manager

## Containers
- Docker
- Private bridge networking

## Home Manager
- Shell
- Terminal
- Git
- Editors
- Desktop
- Applications
- Development

## Maintenance
- Weekly garbage collection
- Weekly store optimisation

## Commands

Update:
nix flake update

Check:
nix flake check

Build:
sudo nixos-rebuild build --flake ~/nix-config#main-pc

Apply:
sudo nixos-rebuild switch --flake ~/nix-config#main-pc
