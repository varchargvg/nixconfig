# My NixOS rice

As of 26 December 2026, commit `936394d` on branch `illogical-impulse`
(<https://github.com/varchargvg/nixconfig>). Commands are for `fish`.

## Overview

| Part | What is used |
|---|---|
| Host | `Default` (ASUS Zenbook, Intel Arc graphics and NPU) |
| Window manager | Hyprland, with end4 (illogical-impulse) config and keybinds |
| Bar | Waybar, `minimal` theme |
| Launcher | wofi, text only on black |
| Notifications | swaync |
| Lock screen | hyprlock |
| Wallpaper | none; Hyprland paints pure black |
| Terminal / editor / files | Kitty / Neovim / lf |
| Browsers | Helium, Chromium |
| Font | Maple Mono NF |

The end4 Quickshell shell is removed. The branch is still named `illogical-impulse` because the Hyprland config comes from it.

**Bar layout:** workspaces on the left; idle inhibitor and clock in the centre; CPU, memory, brightness, volume, network, Bluetooth, tray and battery on the right.

## Where things live

| Path | Contents |
|---|---|
| `hosts/Default/variables.nix` | Choice of terminal, editor, file manager, theme |
| `hosts/Default/configuration.nix` | Imported modules and system options |
| `hosts/Default/host-packages.nix` | Installed packages |
| `modules/core/` | Boot, network, fonts, SDDM, hotspot and so on |
| `modules/desktop/hyprland/programs/waybar/minimal.nix` | Bar modules and style |
| `modules/desktop/hyprland/programs/illogical-impulse/` | Copies the Hyprland config into `~/.config` |
| `modules/hardware/` | Intel video and Zenbook audio |

### Local files (not in git)

Back these up, or a fresh install loses them.

| Path | Contents |
|---|---|
| `~/.config/hypr/custom/keybinds.lua` | `Super` tap disabled, `Super+Space` opens wofi |
| `~/.config/hypr/custom/execs.lua` | Starts waybar and swaync |
| `~/.config/hypr/custom/general.lua` | Black background |
| `~/.config/wofi/` | Launcher config and style |

## NixOS commands

```fish
cd ~/nixconfig
git add -A                                        # flakes ignore untracked files
sudo nixos-rebuild build --flake .#Default        # test without switching
sudo nixos-rebuild switch --flake .#Default       # apply
sudo nixos-rebuild switch --rollback              # previous generation
sudo nixos-rebuild list-generations
nix flake update                                  # update all inputs
nix search nixpkgs <name>                         # replace <name>
nix shell nixpkgs#<name>                          # try without installing
sudo nix-collect-garbage -d                       # frees space, removes old generations
```

The `rebuild` script and the `nh` setting still point to `~/NixOS`, so use the commands above.

## Git

```fish
git status
git diff
git add -u; git commit -m "message"
git switch -c test-something
git switch illogical-impulse; git merge test-something
git push
```

Treat the repo as public and check `git status` before adding new files.

## Keybinds

| Keys | Action |
|---|---|
| `Super+Return` | Terminal |
| `Super+Q` | Close window |
| `Super+Space` | wofi |
| `Super+E` | File manager |
| `Super+W` | Browser |
| `Super+F` | Fullscreen |
| `Super+L` | Lock |

Shortcuts that opened Quickshell panels no longer work. List all binds with `hyprctl binds`.

## Desktop commands

```fish
hyprctl reload                  # reload Hyprland config
hyprctl configerrors            # show config errors
pkill waybar; waybar > /tmp/waybar.log 2>&1 &; disown
wofi --show drun
swaync-client -t                # notification panel
swaync-client -C                # clear notifications
hyprlock
```

## Sound, brightness, screenshots

```fish
wpctl set-volume @DEFAULT_AUDIO_SINK@ 5%+
wpctl set-volume @DEFAULT_AUDIO_SINK@ 5%-
wpctl set-mute @DEFAULT_AUDIO_SINK@ toggle
brightnessctl set 50%
grim -g (slurp) - | wl-copy     # screenshot an area
wiremix                         # audio mixer
```

## Network and Bluetooth

```fish
nmtui                           # Wi-Fi
hotspot-start
hotspot-stop
bluetui                         # Bluetooth
```

## Power

```fish
systemctl suspend
systemctl reboot
systemctl poweroff
```

## Hardware checks

```fish
ls /dev/accel                   # NPU should show accel0
lsmod | grep -E "i915|intel_vpu"
nix shell nixpkgs#libva-utils -c vainfo
nix shell nixpkgs#clinfo -c clinfo -l
```

## Login screen

SDDM theme is set by `sddmTheme` in `variables.nix`. If the greeter breaks, press `Ctrl+Alt+F3`, log in, set it to `jake_the_dog` and rebuild.

## Troubleshooting

```fish
cat /tmp/waybar.log
pgrep -a "waybar|swaync"
journalctl -b -p err
systemctl --failed
```

## Open items

- `modules/core/vivado.nix` is not imported. Check `/usr/bin/gcc --version`; add the import if it fails.
- Podman and Distrobox are still in the pushed config. Remove them if unused.
- The local files above could be moved into Nix so the repo rebuilds the whole setup.
