{ pkgs, ... }:
let
  # Nothing-style palette: black, white, greys and one red accent (#D71921)
  nothingCss = ''
    @define-color accent_color #D71921;
    @define-color accent_bg_color #D71921;
    @define-color accent_fg_color #ffffff;
    @define-color destructive_bg_color #D71921;
    @define-color destructive_fg_color #ffffff;
    @define-color window_bg_color #000000;
    @define-color window_fg_color #ffffff;
    @define-color view_bg_color #000000;
    @define-color view_fg_color #ffffff;
    @define-color headerbar_bg_color #000000;
    @define-color headerbar_fg_color #ffffff;
    @define-color headerbar_border_color #1f1f1f;
    @define-color card_bg_color #0f0f0f;
    @define-color card_fg_color #ffffff;
    @define-color popover_bg_color #0f0f0f;
    @define-color popover_fg_color #ffffff;
    @define-color dialog_bg_color #0f0f0f;
    @define-color dialog_fg_color #ffffff;
    @define-color sidebar_bg_color #050505;
    @define-color sidebar_fg_color #ffffff;
    @define-color theme_bg_color #000000;
    @define-color theme_fg_color #ffffff;
    @define-color theme_base_color #000000;
    @define-color theme_text_color #ffffff;
    @define-color theme_selected_bg_color #D71921;
    @define-color theme_selected_fg_color #ffffff;
    @define-color borders #1f1f1f;
  '';
in
{
  home-manager.sharedModules = [
    (_: {
      qt = {
        enable = true;
        platformTheme.name = "adwaita";
        style.name = "adwaita-dark";
      };

      gtk = {
        enable = true;
        gtk2.force = true;
        theme = {
          name = "Adwaita-dark";
          package = pkgs.gnome-themes-extra;
        };
        iconTheme = {
          package = pkgs.papirus-icon-theme;
          name = "Papirus-Dark";
        };
        gtk3.extraConfig."gtk-application-prefer-dark-theme" = "1";
        gtk4.extraConfig."gtk-application-prefer-dark-theme" = "1";
        gtk3.extraCss = nothingCss;
        gtk4.extraCss = nothingCss;
      };

      home.sessionVariables.ADW_COLOR_SCHEME = "prefer-dark";

      dconf.settings."org/gnome/desktop/interface".color-scheme = "prefer-dark";

      home.pointerCursor = {
        enable = true;
        gtk.enable = true;
        x11.enable = true;
        package = pkgs.bibata-cursors;
        name = "Bibata-Modern-Classic";
        size = 24;
      };
    })
  ];
}
