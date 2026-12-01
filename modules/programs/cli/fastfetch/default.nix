{
  home-manager.sharedModules = [
    (_: {
      programs.fastfetch = {
        enable = false;
      };
      xdg.configFile = {
        "fastfetch/config.jsonc".source = ./config.jsonc;
        "fastfetch/icons" = {
          source = ./icons;
          recursive = true;
        };
      };
    })
  ];
}
