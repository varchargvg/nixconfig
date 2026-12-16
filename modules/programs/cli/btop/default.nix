{ pkgs, ... }:
{
  home-manager.sharedModules = [
    (_: {
      programs.btop = {
        enable = true;
        package = pkgs.btop.override {
          rocmSupport = true;
          cudaSupport = true;
        };
        settings = {
          color_theme = "catppuccin-mocha";
          show_gpu_info = "on";
          cpu_sensor = "auto";
          vim_keys = true;
          rounded_corners = true;
          proc_tree = false;
          show_uptime = true;
          show_coretemp = true;
          show_disks = true;
          only_physical = true;
          io_mode = true;
          io_graph_combined = false;
        };
        themes.catppuccin-mocha = ''
          # Main background, empty for terminal default, need to be empty if you want transparent background
          theme[main_bg]="#000000"

          # Main text color
          theme[main_fg]="#ffffff"

          # Title color for boxes
          theme[title]="#ffffff"

          # Highlight color for keyboard shortcuts
          theme[hi_fg]="#ffffff"

          # Background color of selected item in processes box
          theme[selected_bg]="#1f1f1f"

          # Foreground color of selected item in processes box
          theme[selected_fg]="#ffffff"

          # Color of inactive/disabled text
          theme[inactive_fg]="#707070"

          # Color of text appearing on top of graphs, i.e uptime and current network graph scaling
          theme[graph_text]="#ffffff"

          # Background color of the percentage meters
          theme[meter_bg]="#1f1f1f"

          # Misc colors for processes box including mini cpu graphs, details memory graph and details status text
          theme[proc_misc]="#ffffff"

          # CPU, Memory, Network, Proc box outline colors
          theme[cpu_box]="#D71921" #Mauve
          theme[mem_box]="#ffffff" #Green
          theme[net_box]="#D71921" #Maroon
          theme[proc_box]="#ffffff" #Blue

          # Box divider line and small boxes line color
          theme[div_line]="#5c5c5c"

          # Temperature graph color (Green -> Yellow -> Red)
          theme[temp_start]="#ffffff"
          theme[temp_mid]="#e0e0e0"
          theme[temp_end]="#D71921"

          # CPU graph colors (Teal -> Lavender)
          theme[cpu_start]="#b8b8b8"
          theme[cpu_mid]="#e0e0e0"
          theme[cpu_end]="#ffffff"

          # Mem/Disk free meter (Mauve -> Lavender -> Blue)
          theme[free_start]="#D71921"
          theme[free_mid]="#ffffff"
          theme[free_end]="#ffffff"

          # Mem/Disk cached meter (Sapphire -> Lavender)
          theme[cached_start]="#e0e0e0"
          theme[cached_mid]="#ffffff"
          theme[cached_end]="#ffffff"

          # Mem/Disk available meter (Peach -> Red)
          theme[available_start]="#cccccc"
          theme[available_mid]="#D71921"
          theme[available_end]="#D71921"

          # Mem/Disk used meter (Green -> Sky)
          theme[used_start]="#ffffff"
          theme[used_mid]="#b8b8b8"
          theme[used_end]="#cccccc"

          # Download graph colors (Peach -> Red)
          theme[download_start]="#cccccc"
          theme[download_mid]="#D71921"
          theme[download_end]="#D71921"

          # Upload graph colors (Green -> Sky)
          theme[upload_start]="#ffffff"
          theme[upload_mid]="#b8b8b8"
          theme[upload_end]="#cccccc"

          # Process box color gradient for threads, mem and cpu usage (Sapphire -> Mauve)
          theme[process_start]="#e0e0e0"
          theme[process_mid]="#cccccc"
          theme[process_end]="#D71921"
        '';
      };
    })
  ];
}
