{ pkgs, ... }:
{
  environment.systemPackages = with pkgs; [
    obsidian
    chromium    
    transmission_4-gtk
    helix
    gcc
    jdk21
    # Rust
    rustc
    cargo
    rustfmt
    clippy
    android-tools
    wineWow64Packages.stable
    winetricks
    # ludusavi
    # godot
    # proton-vpn
    # github-desktop
    # pokego # Overlayed
  ];
}
