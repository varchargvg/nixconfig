{ pkgs, ... }:
{
  home-manager.sharedModules = [
    (_: {
      programs.kitty = {
        enable = true;
        font = {
          size = 12.0;
          name = "monospace";
        };
        settings = {
          # True black palette
          background = "#000000";
          foreground = "#e6e6e6";
          cursor = "#ffffff";
          cursor_text_color = "#000000";
          selection_background = "#ffffff";
          selection_foreground = "#000000";
          url_color = "#8ab4f8";
          color0 = "#000000";
          color8 = "#666666";
          color1 = "#ff5f56";
          color9 = "#ff7b72";
          color2 = "#27c93f";
          color10 = "#56d364";
          color3 = "#ffbd2e";
          color11 = "#e3b341";
          color4 = "#58a6ff";
          color12 = "#79c0ff";
          color5 = "#bc8cff";
          color13 = "#d2a8ff";
          color6 = "#39c5cf";
          color14 = "#56d4dd";
          color7 = "#d0d0d0";
          color15 = "#ffffff";
          active_tab_foreground = "#000000";
          active_tab_background = "#ffffff";
          inactive_tab_foreground = "#a0a0a0";
          inactive_tab_background = "#0a0a0a";

          # shell = "${getExe pkgs.tmux}";
          # cursor_trail = 3; # Fancy cursor movements (especially in nixvim)
          # cursor_trail_decay = "0.08 0.3"; # Animation speed
          # cursor_trail_start_threshold = "4";
          strip_trailing_spaces = "smart";
          macos_option_as_alt = "yes";
          macos_quit_when_last_window_closed = true;
          copy_on_select = "yes";
          confirm_os_window_close = 0;
          scrollback_lines = 10000;
          enable_audio_bell = false;
          mouse_hide_wait = 60;
          update_check_interval = 0;
          remember_window_size = "no";

          ## Tabs
          tab_title_template = "{index}";
          active_tab_font_style = "normal";
          inactive_tab_font_style = "normal";
          tab_bar_style = "powerline";
          tab_powerline_style = "round";
        };
        # shellIntegration.mode = "no-sudo";
        keybindings = {
          "ctrl+alt+n" = "launch --cwd=current";
          "alt+w" = "copy_and_clear_or_interrupt";
          "ctrl+y" = "paste_from_clipboard";
          "alt+1" = "goto_tab 1";
          "alt+2" = "goto_tab 2";
          "alt+3" = "goto_tab 3";
          "alt+4" = "goto_tab 4";
          "alt+5" = "goto_tab 5";
          "alt+6" = "goto_tab 6";
          "alt+7" = "goto_tab 7";
          "alt+8" = "goto_tab 8";
          "alt+9" = "goto_tab 9";
          "alt+0" = "goto_tab 10";

          # Tmux
          "ctrl+t" = "launch --cwd=current --type=overlay tmux-sessionizer";
          # "ctrl+t" = "launch --cwd=current --title tmux-sessionizer tmux-sessionizer";
          "ctrl+shift+left" = "no_op";
          "ctrl+shift+right" = "no_op";
        };
      };
    })
  ];
}
