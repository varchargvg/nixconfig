{ pkgs, ... }:
{
  networking.firewall.checkReversePath = "loose";
  networking.firewall.interfaces."ap0" = { allowedUDPPorts = [ 53 67 ]; allowedTCPPorts = [ 53 ]; };

  environment.systemPackages = [
    (pkgs.writeShellApplication {
      name = "hotspot-start";
      runtimeInputs = with pkgs; [ iw iproute2 networkmanager iptables gawk gnugrep coreutils procps ];
      text = builtins.readFile ./hotspot-start.sh;
    })
    (pkgs.writeShellScriptBin "hotspot-stop" ''
      ${pkgs.networkmanager}/bin/nmcli connection down Virtual-Hotspot || true
      ${pkgs.iw}/bin/iw dev ap0 del || true
    '')
  ];
}
