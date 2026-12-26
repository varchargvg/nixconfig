{ ... }:
{
  home-manager.sharedModules = [
    (
      { config, pkgs, ... }:
      let
        install = "$DRY_RUN_CMD ${pkgs.coreutils}/bin/install -Dm644";
      in
      {
        # runs after the rice is copied, so these files win
        home.activation.myDotfiles = config.lib.dag.entryAfter [ "copyIllogicalImpulseConfigs" ] ''
          ${install} ${./keybinds.lua} "$HOME/.config/hypr/custom/keybinds.lua"
          ${install} ${./execs.lua} "$HOME/.config/hypr/custom/execs.lua"
          ${install} ${./general.lua} "$HOME/.config/hypr/custom/general.lua"
          ${install} ${./wofi-config} "$HOME/.config/wofi/config"
          ${install} ${./wofi-style.css} "$HOME/.config/wofi/style.css"
        '';
      }
    )
  ];
}
