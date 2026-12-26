{ host, pkgs, ... }:
let
  inherit (import ../../../../../hosts/${host}/variables.nix) clock24h;
  gpuinfo = pkgs.callPackage ../../scripts/gpuinfo.nix { };
  keyboardswitch = pkgs.callPackage ../../scripts/keyboardswitch.nix { };
in
{
  home-manager.sharedModules = [
    (_: {
      programs.waybar = {
        enable = true;
        settings = {
          mainBar = {
            layer = "top";
            position = "top";
            mode = "dock";
            height = 36;
            exclusive = true;
            passthrough = false;
            gtk-layer-shell = true;
            ipc = true;
            fixed-center = true;
            margin-top = 0;
            margin-left = 0;
            margin-right = 0;
            margin-bottom = 0;

            modules-left = [
              "custom/sidebar-left"
              "hyprland/workspaces"
            ];
            
            modules-center = [
              "idle_inhibitor"
              "clock"
            ];
            
            modules-right = [
              "custom/sidebar-right"
              "cpu"
              "memory"
              "backlight"
              "pulseaudio"
              "pulseaudio#microphone"
              "network"
              "bluetooth"
              "tray"
              "battery"
              "custom/power"
            ];

            "custom/sidebar-left" = { format = "<span font_family='lucide' rise='-2pt'></span>"; tooltip = false; on-click = "qs -c ii ipc call sidebarLeft toggle"; };
            "custom/sidebar-right" = { format = "<span font_family='lucide' rise='-2pt'></span>"; tooltip = false; on-click = "qs -c ii ipc call sidebarRight toggle"; };
            "custom/notification" = {
              tooltip = false;
              format = "{icon}";
              format-icons = {
                notification = "<span font_family='lucide' rise='-2pt'></span><span foreground='red'><sup></sup></span>";
                none = "<span font_family='lucide' rise='-2pt'></span>";
                dnd-notification = "<span font_family='lucide' rise='-2pt'></span><span foreground='red'><sup></sup></span>";
                dnd-none = "<span font_family='lucide' rise='-2pt'></span>";
                inhibited-notification = "<span font_family='lucide' rise='-2pt'></span><span foreground='red'><sup></sup></span>";
                inhibited-none = "<span font_family='lucide' rise='-2pt'></span>";
                dnd-inhibited-notification = "<span font_family='lucide' rise='-2pt'></span><span foreground='red'><sup></sup></span>";
                dnd-inhibited-none = "<span font_family='lucide' rise='-2pt'></span>";
              };
              return-type = "json";
              exec-if = "which swaync-client";
              exec = "swaync-client -swb";
              on-click = "swaync-client -t -sw";
              on-click-right = "swaync-client -d -sw";
              escape = true;
            };

            "custom/colour-temperature" = {
              return-type = "json";
              format = "{icon} {text}K";
              format-icons = { day = "<span font_family='lucide' rise='-2pt'></span>"; night = "<span font_family='lucide' rise='-2pt'></span>"; };
              exec = "${pkgs.writeShellScript "waybar-temp" ''
                wl-gammarelay-rs watch {t} | while read -r t; do
                  if [ "$t" -ge 5500 ]; then a=day; else a=night; fi
                  printf '{"text":"%s","alt":"%s"}\n' "$t" "$a"
                done
              ''}";
              on-scroll-up = "busctl --user -- call rs.wl-gammarelay / rs.wl.gammarelay UpdateTemperature n +100";
              on-scroll-down = "busctl --user -- call rs.wl-gammarelay / rs.wl.gammarelay UpdateTemperature n -100";
            };

            "custom/gpuinfo" = {
              exec = "${gpuinfo}/bin/gpuinfo --tired";
              return-type = "json";
              format = "{text}";
              on-click = "${gpuinfo}/bin/gpuinfo --toggle";
              interval = 5;
              tooltip = true;
              max-length = 80;
            };

            "custom/icon" = {
              exec = "echo ' '";
              format = "{}";
            };

            "mpris" = {
              format = "{player_icon} {title} - {artist}";
              format-paused = "{status_icon} <i>{title} - {artist}</i>";
              player-icons = {
                default = "▶";
                spotify = "";
                mpv = "󰐹";
                vlc = "󰕼";
                firefox = "";
                chromium = "";
                kdeconnect = "";
                mopidy = "";
              };
              status-icons = {
                paused = "⏸";
                playing = "";
              };
              ignored-players = [
                "firefox"
                "chromium"
              ];
              max-length = 30;
            };

            "temperature" = {
              hwmon-path = "/sys/class/hwmon/hwmon1/temp1_input";
              critical-threshold = 83;
              format = "{icon} {temperatureC}°C";
              format-icons = [
                ""
                ""
                ""
              ];
              interval = 10;
            };

            "hyprland/language" = {
              format = "{short}";
              on-click = "${keyboardswitch}/bin/keyboardswitch";
            };

            "hyprland/workspaces" = {
              all-outputs = true;
              active-only = false;
              on-click = "activate";
              persistent-workspaces = {
                "*" = [ 1 2 3 4 5 6 7 8 9 10 ];
              };
            };

            "hyprland/window" = {
              format = "{}";
              separate-outputs = true;
              rewrite = {
                "" = "Desktop";
                "kitty" = "Terminal";
                "zsh" = "Terminal";
                "~" = "Terminal";
              };
              max-length = 1000;
            };

            "idle_inhibitor" = {
              format = "{icon}";
              format-icons = {
                activated = "<span font_family='lucide' rise='-2pt'></span>";
                deactivated = "<span font_family='lucide' rise='-2pt'></span>";
              };
            };

            "clock" = {
              format = if clock24h == true then "{:%a %d %b %R}" else "{:%a %d %b %I:%M %p}";
              format-alt = if clock24h == true then "{:%a %d %b %I:%M %p}" else "{:%a %d %b %R}";
              tooltip-format = "<tt>{calendar}</tt>";
              calendar = {
                mode = "month";
                mode-mon-col = 3;
                on-scroll = 1;
                on-click-right = "mode";
                format = {
                  months = "<span color='#ffffff'><b>{}</b></span>";
                  weekdays = "<span color='#cccccc'><b>{}</b></span>";
                  today = "<span color='#D71921'><b>{}</b></span>";
                };
              };
              actions = {
                on-click-right = "mode";
                on-click-forward = "tz_up";
                on-click-backward = "tz_down";
                on-scroll-up = "shift_up";
                on-scroll-down = "shift_down";
              };
            };

            "cpu" = {
              states = { critical = 85; };
              format-critical = "<span font_family='lucide' rise='-2pt'></span> {usage}%";
              interval = 5;
              format = "<span font_family='lucide' rise='-2pt'></span> {usage}%";
            };

            "memory" = {
              states = { critical = 85; };
              format-critical = "<span font_family='lucide' rise='-2pt'></span> {percentage}%";
              interval = 15;
              format = "<span font_family='lucide' rise='-2pt'></span> {percentage}%";
              tooltip-format = "<span font_family='lucide' rise='-2pt'></span> {used:.1f}GB / {total:.1f}GB";
            };

            "backlight" = {
              format = "{icon} {percent}%";
              format-icons = [ "<span font_family='lucide' rise='-2pt'></span>" "<span font_family='lucide' rise='-2pt'></span>" "<span font_family='lucide' rise='-2pt'></span>" ];
              on-scroll-up = "${pkgs.brightnessctl}/bin/brightnessctl set 2%+";
              on-scroll-down = "${pkgs.brightnessctl}/bin/brightnessctl set 2%-";
            };

            "network" = {
              format-wifi = "{icon}";
              format-icons = [ "<span font_family='lucide' rise='-2pt'></span>" "<span font_family='lucide' rise='-2pt'></span>" "<span font_family='lucide' rise='-2pt'></span>" "<span font_family='lucide' rise='-2pt'></span>" ];
              format-ethernet = "<span font_family='lucide' rise='-2pt'></span> Wired";
              format-linked = "<span font_family='lucide' rise='-2pt'></span> Secure";
              format-disconnected = "<span font_family='lucide' rise='-2pt'></span> Off";
              format-alt = "<span font_family='lucide' rise='-2pt'></span> {signalStrength}%";
              tooltip-format = "<span font_family='lucide' rise='-2pt'></span> {ipaddr} <span font_family='lucide' rise='-2pt'></span> {bandwidthUpBytes} <span font_family='lucide' rise='-2pt'></span> {bandwidthDownBytes}";
            };

            "bluetooth" = {
              format = "<span font_family='lucide' rise='-2pt'></span>";
              format-connected = "<span font_family='lucide' rise='-2pt'></span> {num_connections}";
              format-disabled = "<span font_family='lucide' rise='-2pt'></span>";
              tooltip-format = "<span font_family='lucide' rise='-2pt'></span> {device_alias}";
              tooltip-format-connected = "<span font_family='lucide' rise='-2pt'></span> {device_enumerate}";
              on-click = "sh -c 'pkill -x bluetui || kitty --start-as=normal -o remember_window_size=no -o initial_window_width=700 -o initial_window_height=500 --class=bluetui -e bluetui'";
            };

            "pulseaudio" = {
              format = "{icon} {volume}%";
              format-muted = "<span font_family='lucide' rise='-2pt'></span>";
              on-click = "sh -c 'pkill -x wiremix || kitty --start-as=normal -o remember_window_size=no -o initial_window_width=800 -o initial_window_height=500 --class=wiremix -e wiremix'";
              tooltip-format = "{icon} {desc} // {volume}%";
              scroll-step = 4;
              format-icons = {
                headphone = "<span font_family='lucide' rise='-2pt'></span>";
                hands-free = "<span font_family='lucide' rise='-2pt'></span>";
                headset = "<span font_family='lucide' rise='-2pt'></span>";
                phone = "<span font_family='lucide' rise='-2pt'></span>";
                portable = "<span font_family='lucide' rise='-2pt'></span>";
                car = "<span font_family='lucide' rise='-2pt'></span>";
                default = [ "<span font_family='lucide' rise='-2pt'></span>" "<span font_family='lucide' rise='-2pt'></span>" "<span font_family='lucide' rise='-2pt'></span>" ];
              };
            };

            "pulseaudio#microphone" = {
              format = "{format_source}";
              format-source = "<span font_family='lucide' rise='-2pt'></span> {volume}%";
              format-source-muted = "<span font_family='lucide' rise='-2pt'></span>";
              on-click = "sh -c 'pkill -x wiremix || kitty --start-as=normal -o remember_window_size=no -o initial_window_width=800 -o initial_window_height=500 --class=wiremix -e wiremix'";
              tooltip-format = "{format_source} {source_desc} // {source_volume}%";
              scroll-step = 5;
            };

            "tray" = {
              icon-size = 14; 
              spacing = 6; 
            };

            "battery" = {
              format-critical = "<span font_family='lucide' rise='-2pt'></span> {capacity}%";
              states = {
                good = 95;
                warning = 30;
                critical = 20;
              };
              format = "{icon} {capacity}%";
              format-charging = "<span font_family='lucide' rise='-2pt'></span> {capacity}%";
              format-plugged = "<span font_family='lucide' rise='-2pt'></span> {capacity}%";
              format-alt = "{time} {icon}";
              format-icons = [ "<span font_family='lucide' rise='-2pt'></span>" "<span font_family='lucide' rise='-2pt'></span>" "<span font_family='lucide' rise='-2pt'></span>" "<span font_family='lucide' rise='-2pt'></span>" ];
            };

            "custom/power" = {
              format = "<span font_family='lucide' rise='-2pt'></span>";
              on-click = "qs -c ii ipc call session toggle";
              interval = 86400; 
              tooltip = false;
            };
          };
        };
        style = ''
          * {
            font-family: "Maple Mono NF", "Material Symbols Rounded", monospace;
            font-size: 14px;
            font-weight: bold;
            margin: 0px;
            padding: 0px;
          }

          @define-color base   #000000;
          @define-color mantle #000000;
          @define-color crust  #000000;

          @define-color text     #ffffff;
          @define-color subtext0 #a3a3a3;
          @define-color subtext1 #cccccc;

          @define-color surface0 #141414;
          @define-color surface1 #1f1f1f;
          @define-color surface2 #2b2b2b;

          @define-color overlay0 #5c5c5c;
          @define-color overlay1 #707070;
          @define-color overlay2 #858585;

          @define-color blue      #ffffff;
          @define-color lavender  #ffffff;
          @define-color sapphire  #e0e0e0;
          @define-color sky       #cccccc;
          @define-color teal      #b8b8b8;
          @define-color green     #ffffff;
          @define-color yellow    #e0e0e0;
          @define-color peach     #cccccc;
          @define-color maroon    #D71921;
          @define-color red       #D71921;
          @define-color mauve     #D71921;
          @define-color pink      #cccccc;
          @define-color flamingo  #e0e0e0;
          @define-color rosewater #ffffff;

          window#waybar {
            transition-property: background-color;
            transition-duration: 0.5s;
            background-color: @base;
            border-radius: 0px;
          }

          window#waybar.hidden {
            opacity: 0.2;
          }

          tooltip {
            background: @theme_base_color;
            border-radius: 9px;
          }

          tooltip label {
            color: #ffffff;
            margin-right: 6px;
            margin-left: 6px;
          }

          .modules-left {
            padding-right: 16px;
            padding-left: 3px;
          }
          
          .modules-center {
            padding-right: 6px;
            padding-left: 6px;
          }
          
          .modules-right {
            padding-right: 16px;
            padding-left: 16px;
          }

          #backlight,
          #backlight-slider,
          #battery,
          #bluetooth,
          #clock,
          #cpu,
          #disk,
          #idle_inhibitor,
          #keyboard-state,
          #memory,
          #mode,
          #mpris,
          #network,
          #pulseaudio,
          #pulseaudio-slider,
          #taskbar button,
          #taskbar,
          #temperature,
          #tray,
          #window,
          #wireplumber,
          #workspaces,
          #custom-backlight,
          #custom-cycle_wall,
          #custom-gpuinfo,
          #custom-keybinds,
          #custom-keyboard,
          #custom-light_dark,
          #custom-lock,
          #custom-menu,
          #custom-power_vertical,
          #custom-power,
          #custom-swaync,
          #custom-updater,
          #custom-weather,
          #custom-colour-temperature {
            padding-top: 3px;
            padding-bottom: 3px;
            padding-right: 6px;
            padding-left: 6px;
          }

          #idle_inhibitor {
            color: @blue;
          }

          #bluetooth,
          #backlight {
            color: @blue;
          }

          #battery {
            color: @green;
          }

          @keyframes blink {
            to {
              color: @surface0;
            }
          }

          #battery.critical:not(.charging) {
            background-color: @red;
            color: @theme_text_color;
            animation-name: blink;
            animation-duration: 0.5s;
            animation-timing-function: linear;
            animation-iteration-count: infinite;
            animation-direction: alternate;
            box-shadow: inset 0 -3px transparent;
          }

          #custom-colour-temperature {
            color: @yellow;
          }
          
          #custom-updates {
            color: @blue;
          }
          
          #custom-notification {
            color: #dfdfdf;
            padding: 0px 6px;
            border-radius: 5px;
          }

          #language {
            color: @blue;
          }
          
          #clock {
            color: @yellow;
          }

          #custom-icon {
            font-size: 16px;
            color: #D71921;
          }

          #custom-gpuinfo {
            color: @maroon;
          }

          #cpu {
            color: @yellow;
          }

          #custom-keyboard,
          #memory {
            color: @green;
          }

          #disk {
            color: @sapphire;
          }

          #temperature {
            color: @teal;
          }

          #temperature.critical {
            background-color: @red;
          }

          #tray > .passive {
            -gtk-icon-effect: dim;
          }
          
          #tray > .needs-attention {
            -gtk-icon-effect: highlight;
          }

          #keyboard-state {
            color: @flamingo;
          }

          #workspaces button {
            box-shadow: none;
            text-shadow: none;
            padding: 0px;
            border-radius: 10px;
            padding-left: 5px;
            padding-right: 5px;
            animation: gradient_f 20s ease-in infinite;
            transition: all 0.5s cubic-bezier(.55,-0.68,.48,1.682);
          }

          #workspaces button:hover {
            border-radius: 11px;
            color: @overlay0;
            background-color: @surface0;
            padding-left: 3px;
            padding-right: 3px;
            animation: gradient_f 20s ease-in infinite;
            transition: all 0.3s cubic-bezier(.55,-0.68,.48,1.682);
          }

          #workspaces button.persistent {
            color: @surface1;
            border-radius: 11px;
          }

          #workspaces button.active {
            color: @peach;
            border-radius: 11px;
            padding-left: 9px;
            padding-right: 9px;
            animation: gradient_f 20s ease-in infinite;
            transition: all 0.3s cubic-bezier(.55,-0.68,.48,1.682);
          }

          #workspaces button.urgent {
            color: @red;
            border-radius: 0px;
          }

          #taskbar button.active {
            padding-left: 9px;
            padding-right: 9px;
            animation: gradient_f 20s ease-in infinite;
            transition: all 0.3s cubic-bezier(.55,-0.68,.48,1.682);
          }

          #taskbar button:hover {
            padding-left: 3px;
            padding-right: 3px;
            animation: gradient_f 20s ease-in infinite;
            transition: all 0.3s cubic-bezier(.55,-0.68,.48,1.682);
          }

          #mpris {
            color: @pink;
          }

          #custom-menu {
            color: @rosewater;
          }

          #custom-power {
            color: @red;
          }

          #custom-updater {
            color: @red;
          }

          #custom-light_dark {
            color: @blue;
          }

          #custom-weather {
            color: @lavender;
          }

          #custom-lock {
            color: @maroon;
          }

          #pulseaudio {
            color: @lavender;
          }

          #pulseaudio.bluetooth {
            color: @pink;
          }
          
          #pulseaudio.muted {
            color: @red;
          }

          #window {
            color: @mauve;
          }

          #custom-waybar-mpris {
            color: @lavender;
          }

          #network {
            color: @blue;
          }
          
          #network.disconnected,
          #network.disabled {
            background-color: @surface0;
            color: @text;
          }

          #pulseaudio-slider slider {
            min-width: 0px;
            min-height: 0px;
            opacity: 0;
            background-image: none;
            border: none;
            box-shadow: none;
          }

          #pulseaudio-slider trough {
            min-width: 90px;
            min-height: 6px;
            border-radius: 6px;
          }

          #pulseaudio-slider highlight {
            min-height: 11px;
            border-radius: 6px;
          }

          #backlight-slider slider {
            min-width: 0px;
            min-height: 0px;
            opacity: 0;
            background-image: none;
            border: none;
            box-shadow: none;
          }

          #backlight-slider trough {
            min-width: 90px;
            min-height: 11px;
            border-radius: 6px;
          }

          #backlight-slider highlight {
            min-width: 11px;
            border-radius: 6px;
          }
        '';
      };
    })
  ];
}
