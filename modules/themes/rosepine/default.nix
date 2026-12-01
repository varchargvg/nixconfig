{ host, pkgs, ... }:
{
  home-manager.sharedModules = [
    (
      { config, ... }:
      {
        qt = {
          enable = true;
          platformTheme.name = "gtk3";
          style.name = "gtk3"; # Inherit GTK theme directly since Kvantum is removed
        };
        
        gtk = {
          enable = true;
          gtk2.force = true;
          theme = {
            name = "rose-pine";
            package = pkgs.rose-pine-gtk-theme;
          };
          iconTheme = {
            name = "rose-pine";
            package = pkgs.rose-pine-icon-theme;
          };
          gtk3.extraConfig = {
            "gtk-application-prefer-dark-theme" = "1";
          };
          gtk4.extraConfig = {
            "gtk-application-prefer-dark-theme" = "1";
          };
        };

        home.sessionVariables = {
          ADW_COLOR_SCHEME = "prefer-dark"; # Libadwaita
        };

        dconf.settings = {
          "org/gnome/desktop/interface" = {
            color-scheme = "prefer-dark";
          };
        };

        home.pointerCursor = {
          enable = true;
          gtk.enable = true;
          x11.enable = true;
          package = pkgs.bibata-cursors;
          name = "Bibata-Modern-Classic";
          size = 24;
        };

        xdg.configFile = {
          "gtk-4.0/assets" = {
            force = true;
            source = "${config.gtk.theme.package}/share/themes/${config.gtk.theme.name}/gtk-4.0/assets";
          };
          "gtk-4.0/gtk.css" = {
            force = true;
            source = "${config.gtk.theme.package}/share/themes/${config.gtk.theme.name}/gtk-4.0/gtk.css";
          };
          "gtk-4.0/gtk-dark.css" = {
            force = true;
            source = "${config.gtk.theme.package}/share/themes/${config.gtk.theme.name}/gtk-4.0/gtk-dark.css";
          };
        };
      }
    )
  ];
}
