{ ... }:
{
  home-manager.sharedModules = [
    (_: {
      programs.cava = {
        enable = true;
        settings = {
          general = {
            framerate = 60;
            sensitivity = 100; # Default
            autosens = 1;
          };
          color = {
            gradient = 1;

            # Mocha
            gradient_color_1 = "'#b8b8b8'";
            gradient_color_2 = "'#cccccc'";
            gradient_color_3 = "'#e0e0e0'";
            gradient_color_4 = "'#ffffff'";
            gradient_color_5 = "'#D71921'";
            gradient_color_6 = "'#cccccc'";
            gradient_color_7 = "'#D71921'";
            gradient_color_8 = "'#D71921'";
          };
        };
      };
    })
  ];
}
