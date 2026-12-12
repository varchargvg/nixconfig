
# ❄️ NixOS Configuration

My personal NixOS setup: a Hyprland desktop built with flakes and home-manager.
It is based on [Sly-Harvey/NixOS](https://github.com/Sly-Harvey/NixOS), with my own tweaks.

##  Features

- Declarative, reproducible system using **Nix Flakes**
- **Hyprland** (Wayland) desktop, themed and ready to use
- **home-manager** for user-level config and dotfiles
- **NetworkManager** for networking
- Custom **Wi-Fi hotspot** module (shares the hostel Wi-Fi from the same card)
- `rebuild` helper script for quick rebuilds

##  Structure

```
.
├── flake.nix        # Flake entry point
├── hosts/           # Per-machine configs (hardware, hostname, host options)
├── modules/
│   ├── core/        # System-wide modules (network, hotspot, boot, ...)
│   ├── desktop/     # Hyprland, display manager, themes
│   └── programs/    # Apps and dev tools
├── home/            # home-manager configuration
└── themes/          # Theme definitions
```

> Folder names follow the upstream layout and may differ slightly.

##  Installation

### 1. Boot the NixOS installer and partition/mount

Mount your root at `/mnt` and your EFI partition at `/mnt/boot`.

### 2. Get internet in the installer

```bash
nmcli device wifi connect "SSID" password "PASSWORD"
```

### 3. Clone this repo

```bash
nix-shell -p git
git clone https://github.com/<your-username>/<your-repo> ~/NixOS
cd ~/NixOS
```

### 4. Generate hardware config for the new machine

```bash
nixos-generate-config --root /mnt --show-hardware-configuration > hosts/<hostname>/hardware-configuration.nix
git add .
```

> Flakes only see files tracked by git, so always `git add` new files.

### 5. Install

```bash
nixos-install --root /mnt --flake .#<hostname>
```

Set the root password when prompted, then set your user's password:

```bash
nixos-enter --root /mnt -c 'passwd <username>'
```

### 6. Reboot

```bash
reboot
```

##  Rebuilding

```bash
sudo nixos-rebuild switch --flake ~/NixOS#<hostname>
```

Or use the `rebuild` script from the upstream config.

Update inputs:

```bash
nix flake update
```

##  Hotspot

Defined in `modules/core/hotspot.nix`. It creates a virtual AP interface on the same channel as the upstream Wi-Fi and runs through NetworkManager.

- Start it with `hotspot-start`
- The password is **not** stored in this repo. Put it in `/etc/nixos-secrets/hotspot.env`:

```bash
sudo mkdir -p /etc/nixos-secrets
echo 'HOTSPOT_PASSWORD=yourpassword' | sudo tee /etc/nixos-secrets/hotspot.env
sudo chmod 600 /etc/nixos-secrets/hotspot.env
```

> Adjust the variable name to match what your module reads.

##  Troubleshooting

**`pcieport ... AER: Error of this Agent is reported first`**
Harmless correctable PCIe errors, usually from the Wi-Fi card or slot. To silence them, add to your config:

```nix
boot.kernelParams = [ "pci=noaer" ];
```

**Flake can't find a new file**
Run `git add <file>`. Flakes ignore untracked files.

**System won't boot**
Pick the previous generation in the systemd-boot menu, or boot the installer, mount your partitions and use `nixos-enter --root /mnt`.

##  Credits

- [Sly-Harvey/NixOS](https://github.com/Sly-Harvey/NixOS) for the base configuration
- [NixOS](https://nixos.org), [Hyprland](https://hyprland.org) and [home-manager](https://github.com/nix-community/home-manager)

##  License

Same license as the upstream repo unless stated otherwise. Check the `LICENSE` file.
