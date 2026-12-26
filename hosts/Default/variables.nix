{
  username = "varun"; # auto-set with install.sh, live-install.sh, and rebuild scripts.

  # Desktop Environment
  desktop = "hyprland"; # hyprland, i3, gnome, plasma6

  # Theme & Appearance
  bar = "illogical-impulse"; # waybar, noctalia, wayle
  waybarTheme = "minimal"; # stylish, minimal
  sddmTheme = "waveform"; # astronaut, black_hole, purple_leaves, jake_the_dog, waveform, hyprland_kath
  defaultWallpaper = "<new-wallpaper.png>"; # Change with SUPER + SHIFT + W (Hyprland)
  hyprlockWallpaper = "<new-wallpaper.png>";

  # Default Applications
  terminal = "kitty"; # kitty, alacritty, wezterm
  editor = "neovim"; # neovim, vscode, helix
 # browser = "zen-beta"; # zen-beta, firefox, floorp
  fileManager = "lf"; # yazi, lf, thunar
  shell = "zsh"; # bash, zsh
  games = false; # Enable/Disable gaming module

  # Hardware
  hostname = "nixos";
  videoDriver = "intel"; # nvidia, amdgpu, intel
  nvidiaChannel = "legacy_580"; # stable, latest, beta, legacy_xxx
  bluetoothSupport = true; # Whether your motherboard supports bluetooth
  batterySupport = true; # Whether device has a battery (laptop)

  # Localization
  timezone = "Asia/Kolkata";
  locale = "en_GB.UTF-8";
  clock24h = true;
  kbdLayout = "us";
  kbdVariant = "";
  consoleKeymap = "us";
  capslockAsESC = false;
}
