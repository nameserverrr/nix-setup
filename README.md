# NixOS · Main PC

My desktop, declared with Nix flakes and Home Manager: NixOS unstable, KDE Plasma 6, Docker and QEMU/KVM.

**Hardware:** AMD Ryzen 5 9600X, G.Skill Flare X5 DDR5, Samsung 850 EVO 1 TB (NixOS), Crucial P3 1 TB (Windows).

## Daily use

| Command | What it does |
|---|---|
| `check` | Format, lint and evaluate everything |
| `build` | Build without activating |
| `try` | Activate now, but keep the current boot default |
| `rebuild` | Activate now and make it the boot default |
| `update` | Update `flake.lock` |
| `secrets` | Edit the encrypted secrets |

For risky changes such as a new desktop: make a branch, commit, `try`, and only then `rebuild`. If `try` goes wrong, reboot and you are back on the old system.

New files must be `git add`ed before Nix can see them.

To see which commit is running: `nixos-version --configuration-revision`.

To go back a generation: `sudo nixos-rebuild switch --rollback`, or pick one in the boot menu.

## Layout

```text
flake.nix                    inputs, hosts, checks
shells.nix                   toolchains for projects
secrets/                     encrypted with sops
hosts/main-pc/
├── default.nix              list of modules
├── hardware-configuration.nix
└── modules/                 one file per concern
hosts/installer/             live USB
home/cxl/modules/
├── applications.nix         desktop apps
├── development.nix          everyday dev tools, direnv, Claude Code
├── git.nix                  Git identity and settings
├── plasma.nix               KDE theme, wallpapers, lock and power
└── shell.nix                zsh, aliases, fzf, zoxide
```

System modules hold what the machine needs. Anything personal goes in `home/cxl`.

Unfree packages must be named in `hosts/main-pc/modules/nix.nix`.

## Project toolchains

PHP, Rust, Go and .NET are not installed globally. Each project asks for what it needs:

```sh
echo 'use flake ~/nix-config#rust' > .envrc   # or php, go, dotnet
direnv allow
```

The tools then load whenever you `cd` in. Without a project: `nix develop ~/nix-config#go`.

## Secrets

Secrets live encrypted in `secrets/main-pc.yaml`, which is safe to commit, and are decrypted to `/run/secrets` at boot. Run `secrets` to edit them, then `rebuild`.

**Back up `~/.config/sops/age/keys.txt` somewhere off this machine, such as a password manager.** Without it the secrets cannot be recovered. Never commit it.

## Notifications

Failures of Docker, libvirt, smartd and Nix garbage collection are sent to [ntfy](https://ntfy.sh). To turn it on, run `secrets`, set `ntfy_url` to `https://ntfy.sh/YOUR-LONG-RANDOM-TOPIC`, run `rebuild`, then test with `ntfy-send "It works"`.

## Reinstalling

1. Run `nix build .#installer-iso`, write `result/iso/*.iso` to a USB stick and boot it. It logs in by itself.
2. Partition and mount the target at `/mnt`, with the EFI partition at `/mnt/boot`. **Leave the Windows disk alone.**
3. Copy the config, put the backed-up age key in place and regenerate the hardware file, because the disk UUIDs will have changed:

   ```sh
   sudo mkdir -p /mnt/home/cxl
   sudo cp -rL /etc/nix-config /mnt/home/cxl/nix-config
   sudo chmod -R u+w /mnt/home/cxl/nix-config
   sudo install -D -m 600 /path/to/keys.txt /mnt/home/cxl/.config/sops/age/keys.txt
   sudo nixos-generate-config --root /mnt --show-hardware-config \
     | sudo tee /mnt/home/cxl/nix-config/hosts/main-pc/hardware-configuration.nix
   sudo nixos-install --flake /mnt/home/cxl/nix-config#main-pc
   sudo nixos-enter --root /mnt -c 'passwd cxl && chown -R cxl:users /home/cxl'
   ```

The copy on the USB has no Git history. Clone the repo again afterwards.

**Not covered:** VM disks, Docker volumes and databases. There are no backups yet, see `TODO.md`.
