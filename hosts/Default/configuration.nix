{ lib, pkgs, inputs, ... }:
let
  vars = import ./variables.nix;
in
{
  imports = [
    ../../modules/hardware/audio/zenbook-cs35l41.nix
    ./hardware-configuration.nix
    ./host-packages.nix

    # Core Modules (Be careful here)
    ../../modules/scripts
    ../../modules/core/boot.nix
    ../../modules/core/bash.nix
    ../../modules/core/zsh.nix
    ../../modules/core/starship.nix
    ../../modules/core/fonts.nix
    ../../modules/core/hardware.nix
    ../../modules/core/network.nix
    ../../modules/core/dns.nix
    ../../modules/core/nh.nix
    ../../modules/core/packages.nix
    ../../modules/core/printing.nix
    ../../modules/core/sddm.nix
    ../../modules/core/security.nix
    ../../modules/core/services.nix
    ../../modules/core/system.nix
    ../../modules/core/users.nix
    ../../modules/core/hotspot.nix
    # ../../modules/core/syncthing.nix
    # ../../modules/core/jellyfin.nix
    # ../../modules/core/dlna.nix
    # ../../modules/core/flatpak.nix
    # ../../modules/core/virtualisation.nix

    # Optional
    # ../../modules/hardware/drives # My personal drives
    ../../modules/hardware/video/${vars.videoDriver}.nix
    ../../modules/desktop/${vars.desktop}

    ../../modules/programs/terminal/${vars.terminal}
    ../../modules/programs/editor/${vars.editor}
    ../../modules/programs/file-manager/${vars.fileManager}
    ../../modules/programs/cli/tmux
    ../../modules/programs/cli/direnv
    ../../modules/programs/cli/lazygit
    ../../modules/programs/cli/btop
    # ../../modules/programs/cli/cava
     ../../modules/programs/cli/fastfetch
     ../../modules/programs/media/discord
    # ../../modules/programs/media/spicetify
    # ../../modules/programs/media/youtube-music
    # ../../modules/programs/media/thunderbird
    # ../../modules/programs/media/obs-studio
    ../../modules/programs/media/mpv
    ../../modules/programs/misc/tlp
    # ../../modules/programs/misc/lact # GPU fan, clock and power configuration
  ]
  ++ lib.optional (vars.games == true) ../../modules/core/games.nix;
  nixpkgs.config.allowUnfree = true;
  




  # Enable Podman as the container backend
  virtualisation.podman = {
    enable = true;
    # Create an alias so commands looking for 'docker' use 'podman'
    dockerCompat = true;
  };

  # Install Distrobox
  environment.systemPackages = with pkgs; [
    distrobox
    xorg.xhost
  ];

  


# Force the kernel to explicitly load the netfilter compatibility module
  boot.kernelModules = [ "ip_tables" "br_netfilter" ];
  

  nixpkgs.overlays = [ inputs.helium-flake.overlays.default ];

 


  programs.localsend = {
    enable = true;
    openFirewall = true; # Automatically punches port 53317 (TCP/UDP) through the NixOS firewall
  };

  users.users.varun.extraGroups = ["adbusers" "video" "render"];



  

  
  networking.nftables.enable = true;



    # Tailscale & Second Monitor (wayvnc) Firewall
    # Bypass DNS/bootstrap hang for Tailscale
  networking.extraHosts = ''
    192.200.0.114 controlplane.tailscale.com
    192.200.0.112 login.tailscale.com
    199.165.136.100 log.tailscale.com
  '';

  # Enable Tailscale & allow wayvnc on tailscale0




  services.throttled.enable = false; # Enable power-profiles-daemon (if you want standard power management): 
  services.power-profiles-daemon.enable = false;
  
}
