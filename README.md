# NixOS · Main PC

My desktop, declared with Nix flakes and Home Manager: NixOS unstable, KDE Plasma 6 and Hyprland, Docker and QEMU/KVM.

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
├── hyprland/                Hyprland look, keys, bar, launcher and dock
├── plasma.nix               KDE theme, dock, wallpapers, lock and power
├── shell.nix                zsh, aliases, fzf, zoxide
└── terminal.nix             kitty and the oh-my-posh prompt
```

System modules hold what the machine needs. Anything personal goes in `home/cxl`.

Unfree packages must be named in `hosts/main-pc/modules/nix.nix`.

## Install an app

```sh
cal-nixinst vlc     # install, and save it in home/cxl/packages.json
cal-nixrm vlc       # remove
cal-nixlist         # what was installed this way
```

Find names on [search.nixos.org](https://search.nixos.org/packages).

## Hyprland

Pick Plasma or Hyprland on the login screen. They do not affect each other. Super is the Windows key.

| Keys | Action |
|---|---|
| Tap Super, Super+A, or the first dock icon | Launchpad: every app in a grid |
| Super+Space | Search and open apps |
| Super+Return, Super+E, Super+B | Terminal, files, browser |
| Super+Q | Close window |
| Super+D | Show the desktop, and bring everything back |
| Super+F, Super+T | Fullscreen, switch between free and tiled |
| Super+left or right | Snap to half. Two halves share the screen: resize one and the other follows |
| Super+up, Super+down | Fill the screen, back to the middle |
| Drag a window to an edge or corner | Snap to a half or quarter; the top fills the screen |
| Super+Shift+arrows | Move focus |
| Super+1 to 0, with Shift | Go to workspace, send window there |
| Super+left or right mouse drag | Move or resize |
| Super+C, Super+V, Super+X | Copy, paste, cut, in every app and the terminal |
| Super+Shift+V | Clipboard history |
| Print, Super+Shift+S | Screenshot of everything, of an area |
| Super+L, Super+Escape | Lock, power menu |

Right-click the [dock](https://github.com/nick-friedrich/hyprland-dock) to add or remove apps, and drag to reorder. It saves this in `~/.config/hyprland-dock/dock.json`. Delete that file to go back to the defaults.

After editing `hyprland.lua`, check it with `Hyprland --verify-config -c home/cxl/modules/hyprland/hyprland.lua`.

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
