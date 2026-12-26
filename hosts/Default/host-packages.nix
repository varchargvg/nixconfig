{ pkgs,inputs, ... }:

let
  sioyek-pptx = pkgs.writeShellApplication {
    name = "sioyek-pptx";
    runtimeInputs = with pkgs; [
      libreoffice-fresh
      sioyek
      coreutils
    ];
    text = ''
      if [ $# -eq 0 ]; then
        echo "Usage: sioyek-pptx <file.pptx>"
        exit 1
      fi

      input_file=$(realpath "$1")
      cache_dir="''${XDG_CACHE_HOME:-$HOME/.cache}/pptx-sioyek"
      mkdir -p "$cache_dir"

      file_hash=$(sha256sum "$input_file" | cut -d' ' -f1)
      base_name=$(basename "''${input_file%.*}")
      target_pdf="$cache_dir/''${base_name}-''${file_hash:0:8}.pdf"

      if [ ! -f "$target_pdf" ]; then
        tmp_dir=$(mktemp -d)
        libreoffice --headless --convert-to pdf --outdir "$tmp_dir" "$input_file" >/dev/null 2>&1
        mv "$tmp_dir/$base_name.pdf" "$target_pdf"
        rmdir "$tmp_dir"
      fi

      exec sioyek "$target_pdf"
    '';
  };

  sioyek-pptx-desktop = pkgs.makeDesktopItem {
    name = "sioyek-pptx";
    desktopName = "Sioyek (PPTX Viewer)";
    exec = "${sioyek-pptx}/bin/sioyek-pptx %f";
    mimeTypes = [
      "application/vnd.openxmlformats-officedocument.presentationml.presentation"
      "application/vnd.ms-powerpoint"
    ];
    terminal = false;
  };
in
{
  environment.systemPackages = with pkgs; [
    # Sioyek & PPTX auto-converter
    sioyek
    sioyek-pptx
    sioyek-pptx-desktop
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

