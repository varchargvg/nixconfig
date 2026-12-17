{ pkgs, ... }:
{
  environment.systemPackages = with pkgs; [
    quickshell
    brightnessctl
    wireplumber
    networkmanager
    bluez
    curl
    gawk
    gnugrep
    coreutils
  ];

  home-manager.sharedModules = [
    (_: {
      xdg.configFile = {
        "quickshell/shell.qml".source = ./shell.qml;
        "quickshell/status.sh" = {
          source = ./status.sh;
          executable = true;
        };
      };
    })
  ];
}
