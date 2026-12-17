{
  inputs,
  host,
  pkgs,
  ...
}:
let
  inherit (import ../../../../hosts/${host}/variables.nix) terminal;
  system = pkgs.stdenv.hostPlatform.system;
  sly-nixvim = inputs.nixvim.packages.${system}.default;
in
{
  home-manager.sharedModules = [
    (_: {
      home.packages = with pkgs; [
        git ripgrep fd lazygit
        
        # 1. Install standard raw Neovim (provides 'bin/nvim')
        neovim
        
        # 2. Wrapper for LazyVim (points Neovim to ~/.config/nvim-dev)
        (pkgs.writeShellScriptBin "lazyvim" ''
          NVIM_APPNAME=nvim-dev exec nvim "$@"
        '')

        # 3. Wrapper for Sly-Harvey's Nixvim (mapped ONLY to 'nixvim')
        (pkgs.writeShellScriptBin "nixvim" ''
          exec ${sly-nixvim}/bin/nvim -c "luafile ${./nothing.lua}" "$@"
        '')
      ];

      # Link your LazyVim configuration to ~/.config/nvim-dev
      xdg.configFile."nvim-dev" = {
        source = ../../../../modules/nvim-dev;
        recursive = true;
      };

      xdg.configFile."nvim/colors/nothing.lua".source = ./nothing.lua;

      xdg.desktopEntries = {
        "nixvim" = {
          name = "Nixvim";
          genericName = "Text Editor";
          exec = "${pkgs.${terminal}}/bin/${terminal} --class \"nvim-wrapper\" -e nixvim %F";
          icon = "nvim";
          categories = [ "Development" "TextEditor" ];
          terminal = false;
        };
      };
    })
  ];
}
