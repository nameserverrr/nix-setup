# NixOS · Main PC

A personal, modular NixOS configuration for my desktop.

Built with Nix Flakes and Home Manager, featuring KDE Plasma 6, Docker, and QEMU/KVM virtualisation.

## System Overview

| Component | Configuration |
|---|---|
| Operating System | NixOS Unstable |
| Architecture | x86_64-linux |
| Configuration | Nix Flakes |
| Desktop Environment | KDE Plasma 6 |
| Display Manager | SDDM |
| Bootloader | systemd-boot |
| Audio | PipeWire |
| User Environment | Home Manager |
| Networking | NetworkManager |

## Hardware

| Component | Hardware |
|---|---|
| CPU | AMD Ryzen 5 9600X |
| Memory | G.Skill Flare X5 DDR5 |
| Storage | Samsung 850 EVO SSD |

## Virtualisation

Virtual machine management using QEMU/KVM and libvirt.

- QEMU/KVM
- libvirt
- OVMF firmware
- SPICE
- swtpm
- virt-manager

## Containers

Docker-based container management with dedicated networking.

- Docker Engine
- Private bridge networking
- Dedicated hosting network

## Configuration Architecture

The configuration is split into two main areas:

- **Hosts:** System-level NixOS configuration and hardware-specific settings.
- **Home:** User-level configuration managed through Home Manager.

Each area is organised into independent modules to keep configuration maintainable and reusable.

### Home Manager Modules

| Module | Responsibility |
|---|---|
| Applications | User applications and packages |
| Desktop | KDE desktop preferences |
| Development | Development tools and environments |
| Editors | Editor configuration |
| Git | Git configuration |
| Shell | Zsh, aliases and shell environment |

### NixOS System Modules

| Module | Responsibility |
|---|---|
| Applications | System-wide packages |
| Audio | PipeWire configuration |
| Boot | Bootloader and boot settings |
| Containers | Docker and container networking |
| Desktop | KDE Plasma and display manager |
| Hardware | Hardware-specific configuration |
| Maintenance | System maintenance and scheduled jobs |
| Networking | NetworkManager, DNS and firewall |
| Notifications | ntfy notifications |
| Services | System services |
| Storage | Mounts, application data and storage management |
| System | Locale and Nix settings |
| Users | User accounts and permissions |
| Virtualisation | QEMU/KVM and libvirt |

## Maintenance

Routine system maintenance is managed declaratively through systemd services and timers.

- Weekly Nix garbage collection
- Weekly Nix store optimisation

## Repository Structure

```text
nix-config/
├── flake.nix
├── flake.lock
├── README.md
│
├── hosts/
│   └── main-pc/
│       ├── default.nix
│       ├── hardware-configuration.nix
│       └── modules/
│           ├── applications/
│           ├── audio/
│           ├── boot/
│           ├── containers/
│           ├── desktop/
│           ├── hardware/
│           ├── maintenance/
│           ├── networking/
│           ├── notifications/
│           ├── services/
│           ├── storage/
│           ├── system/
│           ├── users/
│           └── virtualisation/
│
└── home/
    └── cxl/
        ├── default.nix
        └── modules/
            ├── applications/
            ├── desktop/
            ├── development/
            ├── editors/
            ├── git/
            └── shell/
```
