{ pkgs, lib, ... }:

{
  # 1. Keep Cirrus Logic CS35L41 smart amps and Intel SOF controller awake (-110 timeout fix)
  services.udev.extraRules = '' 
    ACTION=="add|change", SUBSYSTEM=="spi", KERNEL=="spi1-CSC3551:00-cs35l41-hda.*", ATTR{power/control}="on"
    ACTION=="add|change", SUBSYSTEM=="pci", KERNEL=="0000:00:1f.3", ATTR{power/control}="on"
  '';

  # 2. Prevent PipeWire XRUNs / static when running EasyEffects Dolby Atmos convolver
  services.pipewire.extraConfig.pipewire."92-low-latency" = {
    "context.properties" = {
      "default.clock.rate" = 48000;
      "default.clock.quantum" = lib.mkForce 1024;
      "default.clock.min-quantum" = lib.mkForce 512;
      "default.clock.max-quantum" = lib.mkForce 2048;
    };
  };

  # 3. Unmute Master/Speaker and cap Speaker at 80% on boot (prevents CS35L41 clipping)
  systemd.services.zenbook-alsa-init = {
    description = "Unmute and set safe gain on Zenbook CS35L41 speakers";
    after = [ "sound.target" ];
    wantedBy = [ "multi-user.target" ];
    serviceConfig = {
      Type = "oneshot";
      RemainAfterExit = true;
      ExecStart = pkgs.writeShellScript "zenbook-alsa-init" '' 
        ${pkgs.alsa-utils}/bin/amixer -c 0 sset Master unmute 100%
        ${pkgs.alsa-utils}/bin/amixer -c 0 sset Speaker unmute 80%
      '';
    };
  };
}
