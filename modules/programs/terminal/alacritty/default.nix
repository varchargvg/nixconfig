{
  lib,
  pkgs,
  ...
}:
{
  home-manager.sharedModules = [
    (_: {
      programs.alacritty =
        let
          inherit (lib) getExe;
        in
        {
          enable = true;
          settings = {
            colors = {
              primary = {
                background = "#000000";
                foreground = "#ffffff";
                dim_foreground = "#707070";
                bright_foreground = "#ffffff";
              };

              cursor = {
                text = "#000000";
                cursor = "#ffffff";
              };

              vi_mode_cursor = {
                text = "#000000";
                cursor = "#ffffff";
              };

              search = {
                matches = {
                  foreground = "#000000";
                  background = "#a3a3a3";
                };
                focused_match = {
                  foreground = "#000000";
                  background = "#ffffff";
                };
              };

              footer_bar = {
                foreground = "#000000";
                background = "#a3a3a3";
              };

              hints = {
                start = {
                  foreground = "#000000";
                  background = "#e0e0e0";
                };
                end = {
                  foreground = "#000000";
                  background = "#a3a3a3";
                };
              };

              selection = {
                text = "#000000";
                background = "#ffffff";
              };

              normal = {
                black = "#1f1f1f";
                red = "#D71921";
                green = "#ffffff";
                yellow = "#e0e0e0";
                blue = "#ffffff";
                magenta = "#cccccc";
                cyan = "#b8b8b8";
                white = "#cccccc";
              };

              bright = {
                black = "#2b2b2b";
                red = "#D71921";
                green = "#ffffff";
                yellow = "#e0e0e0";
                blue = "#ffffff";
                magenta = "#cccccc";
                cyan = "#b8b8b8";
                white = "#a3a3a3";
              };

              indexed_colors = [
                {
                  index = 16;
                  color = "#cccccc";
                }
                {
                  index = 17;
                  color = "#ffffff";
                }
              ];
            };

            font.size = 12.0;

            window = {
              decorations = "full";
              dynamic_padding = false;
              startup_mode = "Maximized";

              padding.x = 0;
              padding.y = 0;
              dimensions.columns = 100;
              dimensions.lines = 30;
              class.general = "Alacritty";
              class.instance = "Alacritty";
            };

            terminal.shell = {
              program = "${getExe pkgs.zsh}";
            };

            keyboard.bindings = [
              {
                chars = "cd $(${getExe pkgs.fd} . /mnt/work /mnt/work/dev/ /run /run/current-system ~/.local/ ~/ --max-depth 2 | fzf)\r";
                key = "F";
                mods = "Control";
              }
              {
                chars = "tmux-sessionizer\r";
                key = "T";
                mods = "Control";
              }
              {
                action = "Paste";
                key = "Y";
                mods = "Control";
              }
              {
                action = "Copy";
                key = "W";
                mods = "Alt";
              }
              {
                action = "SpawnNewInstance";
                key = "Return";
                mods = "Super|Shift";
              }
            ];

            selection = {
              save_to_clipboard = false;
              semantic_escape_chars = ",│`|:\"' ()[]{}<>\t";
            };

            scrolling = {
              history = 10000;
              multiplier = 3;
            };
          };
        };
    })
  ];
}
