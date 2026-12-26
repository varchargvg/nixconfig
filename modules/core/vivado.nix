{ pkgs, ... }:
{
  # XSim expects GCC at /usr/bin
  systemd.tmpfiles.rules = [
    "L+ /usr/bin/gcc - - - - ${pkgs.gcc}/bin/gcc"
    "L+ /usr/bin/g++ - - - - ${pkgs.gcc}/bin/g++"
  ];
}
