# NixOS · Main PC

Personal, modular NixOS configuration for my main desktop.

Built around Nix Flakes, KDE Plasma 6, Home Manager, Docker and QEMU/KVM.

---

## System Overview

| Component | Configuration |
|---|---|
| OS | NixOS Unstable |
| Architecture | x86_64-linux |
| Package Management | Nix Flakes |
| Desktop | KDE Plasma 6 |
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
| Architecture | x86_64 |

## Virtualisation

- QEMU/KVM
- libvirt
- OVMF firmware
- SPICE
- swtpm
- virt-manager

## Containers

- Docker Engine
- Private bridge networking
- Dedicated hosting network

## Home Manager

User-level configuration is organised into independent modules.

| Module | Purpose |
|---|---|
| Applications | User applications |
| Desktop | KDE preferences |
| Development | Development environments |
| Editors | Editor configuration |
| Git | Git configuration |
| Shell | Zsh and aliases |
| Terminal | Terminal configuration |

## System Modules

| Module | Purpose |
|---|---|
| Boot | Bootloader configuration |
| Audio | PipeWire |
| Desktop | KDE Plasma |
| Networking | NetworkManager and DNS |
| Users | User accounts and permissions |
| Applications | System packages |
| Hardware | Hardware configuration |
| Storage | Mounts and application storage |
| Virtualisation | QEMU/KVM and libvirt |
| Containers | Docker |
| Services | System services |
| Maintenance | Scheduled maintenance |
| System | Locale and Nix settings |

## Maintenance

Managed declaratively through systemd timers.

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
            ├── shell/
            └── terminal/
```

## Usage

Run commands from the repository root.

### Update Flake Inputs

```bash
nix flake update
```

### Validate Configuration

```bash
nix flake check
```

### Build Without Applying

```bash
sudo nixos-rebuild build --flake ~/nix-config#main-pc
```

### Apply Configuration

```bash
sudo nixos-rebuild switch --flake ~/nix-config#main-pc
```

### Update System

```bash
sudo nixos-rebuild switch --upgrade --flake ~/nix-config#main-pc
```

## Adding Packages

System-wide packages:

```text
hosts/main-pc/modules/applications/packages.nix
```

User applications:

```text
home/cxl/modules/applications/
```

Development tools:

```text
home/cxl/modules/development/
```

## Philosophy

- Declarative system configuration
- Modular NixOS architecture
- Reproducible builds using Flakes
- User configuration managed through Home Manager
- Minimal unnecessary services
- System maintenance managed through systemd timers

---

*Personal NixOS configuration · Main PC*
