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
              "hyprland/workspaces"
            ];
            
            modules-center = [
              "idle_inhibitor"
              "clock"
            ];
            
            modules-right = [
              "cpu"
              "memory"
              "backlight"
              "custom/colour-temperature"
              "pulseaudio"
              "network"
              "bluetooth"
              "tray"
              "battery"
              "custom/power"
            ];

            "custom/notification" = {
              tooltip = false;
              format = "{icon}";
              format-icons = {
                notification = "<span foreground='red'><sup></sup></span>";
                none = "";
                dnd-notification = "<span foreground='red'><sup></sup></span>";
                dnd-none = "";
                inhibited-notification = "<span foreground='red'><sup></sup></span>";
                inhibited-none = "";
                dnd-inhibited-notification = "<span foreground='red'><sup></sup></span>";
                dnd-inhibited-none = "";
              };
              return-type = "json";
              exec-if = "which swaync-client";
              exec = "swaync-client -swb";
              on-click = "swaync-client -t -sw";
              on-click-right = "swaync-client -d -sw";
              escape = true;
            };

            "custom/colour-temperature" = {
              format = "{icon} {}K";
              format-icons = "󰌵"; 
              exec = "wl-gammarelay-rs watch {t}";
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
              format = "<span font_family='Material Symbols Rounded' size='13pt'>{icon}</span>";
              format-icons = {
                activated = "coffee";
                deactivated = "bedtime";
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
              interval = 5;
              format = "<span font_family='Material Symbols Rounded' size='13pt'>developer_board</span> {usage}%";
            };

            "memory" = {
              interval = 15;
              format = "<span font_family='Material Symbols Rounded' size='13pt'>memory</span> {percentage}%";
              tooltip-format = "󰍛 {used:.1f}GB / {total:.1f}GB";
            };

            "backlight" = {
              format = "<span font_family='Material Symbols Rounded' size='13pt'>{icon}</span> {percent}%";
              format-icons = [ "brightness_low" "brightness_medium" "brightness_high" ];
              on-scroll-up = "${pkgs.brightnessctl}/bin/brightnessctl set 2%+";
              on-scroll-down = "${pkgs.brightnessctl}/bin/brightnessctl set 2%-";
            };

            "network" = {
              format-wifi = "<span font_family='Material Symbols Rounded' size='13pt'>{icon}</span>";
              format-icons = [ "signal_wifi_0_bar" "signal_wifi_4_bar" ];
              format-ethernet = "<span font_family='Material Symbols Rounded' size='13pt'>settings_ethernet</span>";
              format-linked = "󰤪 Secure";
              format-disconnected = "<span font_family='Material Symbols Rounded' size='13pt'>wifi_off</span>";
              format-alt = "󰤨 {signalStrength}%";
              tooltip-format = "󱘖 {ipaddr}  {bandwidthUpBytes}  {bandwidthDownBytes}";
            };

            "bluetooth" = {
              format = "<span font_family='Material Symbols Rounded' size='13pt'>bluetooth</span>";
              format-connected = "<span font_family='Material Symbols Rounded' size='13pt'>bluetooth_connected</span>";
              format-disabled = "<span font_family='Material Symbols Rounded' size='13pt'>bluetooth_disabled</span>";
              tooltip-format = "󰂯 {device_alias}";
              tooltip-format-connected = "󰂱 {device_enumerate}";
              on-click = "sh -c 'pkill -x bluetui || kitty --start-as=normal -o remember_window_size=no -o initial_window_width=700 -o initial_window_height=500 --class=bluetui -e bluetui'";
            };

            "pulseaudio" = {
              format = "<span font_family='Material Symbols Rounded' size='13pt'>{icon}</span> {volume}%";
              format-muted = "<span font_family='Material Symbols Rounded' size='13pt'>volume_off</span> {volume}%";
              on-click = "sh -c 'pkill -x wiremix || kitty --start-as=normal -o remember_window_size=no -o initial_window_width=800 -o initial_window_height=500 --class=wiremix -e wiremix'";
              tooltip-format = "{icon} {desc} // {volume}%";
              scroll-step = 4;
              format-icons = {
                headphone = "headphones";
                hands-free = "headset_mic";
                headset = "headset_mic";
                phone = "call";
                portable = "speaker";
                car = "directions_car";
                default = [ "volume_mute" "volume_down" "volume_up" ];
              };
            };

            "pulseaudio#microphone" = {
              format = "<span font_family='Material Symbols Rounded' size='13pt'>{icon}</span> {volume}%";
              format-icons = [ "volume_mute" "volume_down" "volume_up" ];
              format-source = "󰍬 {volume}%";
              format-source-muted = "󰍭";
              on-click = "sh -c 'pkill -x wiremix || kitty --start-as=normal -o remember_window_size=no -o initial_window_width=800 -o initial_window_height=500 --class=wiremix -e wiremix'";
              tooltip-format = "{format_source} {source_desc} // {source_volume}%";
              scroll-step = 5;
            };

            "tray" = {
              icon-size = 14; 
              spacing = 6; 
            };

            "battery" = {
              states = {
                good = 95;
                warning = 30;
                critical = 20;
              };
              format = "<span font_family='Material Symbols Rounded' size='13pt'>{icon}</span> {capacity}%";
              format-charging = "<span font_family='Material Symbols Rounded' size='13pt'>battery_charging_full</span> {capacity}%";
              format-plugged = "<span font_family='Material Symbols Rounded' size='13pt'>power</span> {capacity}%";
              format-alt = "{time} {icon}";
              format-icons = [ "battery_0_bar" "battery_1_bar" "battery_2_bar" "battery_3_bar" "battery_4_bar" "battery_5_bar" "battery_6_bar" "battery_full" ];
            };

            "custom/power" = {
              format = "<span font_family='Material Symbols Rounded' size='13pt'>power_settings_new</span>";
              on-click = "wlogout -b 4";
              interval = 86400; 
              tooltip = false;
            };
          };
        };
        style = builtins.readFile ./quickshell.css;
      };
    })
  ];
}
