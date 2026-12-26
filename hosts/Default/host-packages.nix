{ pkgs,inputs, ... }:

{
  environment.systemPackages = with pkgs; [
    sioyek
    # virtual hotspot setup 
    inputs.nmcli-hotspot.packages.${pkgs.stdenv.hostPlatform.system}.default
    neovim
    tree-sitter
    gcc
    gnumake
    nodejs
    ripgrep
    fd
    lazygit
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
    wl-gammarelay-rs

    material-symbols
    maple-mono.NF
    fastfetch
  

    steam-run
    localsend
    scrcpy
    wayvnc
    gnirehtet
    
    feh
    chromium
    swaynotificationcenter
    bluetui
    wiremix
    wofi
    helium
    discord
    obsidian
    # ludusavi
    # godot
    # proton-vpn
    # github-desktop
    # Overlayed
  ];
}

