{ pkgs, ... }:
{
  fonts = {
    fontDir.enable = true;
    packages = with pkgs; [
      # Nerd Fonts
      maple-mono.NF
      pkgs.nerd-fonts.jetbrains-mono
      nerd-fonts.ubuntu
      nerd-fonts.symbols-only

      # Normal Fonts
      noto-fonts
      noto-fonts-color-emoji
      rubik

      # Icon Fonts
      material-symbols
      (callPackage ./lucide.nix { })
    ];
    fontconfig = {
      enable = true;
      antialias = true;
      defaultFonts = {
        monospace = [ "Maple Mono NF" "Symbols Nerd Font" ];
        sansSerif = [ "Maple Mono NF" "Symbols Nerd Font" ];
        serif = [ "Maple Mono NF" "Symbols Nerd Font" ];
        emoji = [ "Noto Color Emoji" ];
      };
    };
  };
}
