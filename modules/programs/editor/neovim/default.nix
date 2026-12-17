{
 pkgs,
 ...
}:
{
 home-manager.sharedModules = [
   (_: {
     home.packages = with pkgs; [
       git
       ripgrep
       fd
       lazygit
       neovim
       (pkgs.writeShellScriptBin "lazyvim" "NVIM_APPNAME=nvim-dev exec ${pkgs.neovim}/bin/nvim \"$@\"")
     ];

     xdg.configFile."nvim-dev" = {
       source = ../../../../modules/nvim-dev;
       recursive = true;
     };
   })
 ];
}
