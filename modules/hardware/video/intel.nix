{ pkgs, lib, config, ... }:
{
  nixpkgs.config.packageOverrides = pkgs: {
    intel-vaapi-driver = pkgs.intel-vaapi-driver.override { enableHybridCodec = true; };
  };

  environment.sessionVariables = lib.optionalAttrs config.programs.hyprland.enable {
    LIBVA_DRIVER_NAME = "iHD";
 };

  environment.variables = {
    LD_LIBRARY_PATH = lib.mkDefault "/run/opengl-driver/lib";
  };

  boot.kernelParams = [
    "intel_pstate=active"
    #"i915.enable_guc=2" # Enable GuC/HuC firmware loading
    #"i915.enable_psr=1" # Panel Self Refresh for power savings
    #"i915.enable_fbc=1" # Framebuffer compression
    #"i915.fastboot=1" # Skip unnecessary mode sets at boot
    "mem_sleep_default=deep" # Allow deepest sleep states
    #"i915.enable_dc=2" # Display power saving
    "nvme.noacpi=1" # Helps with NVME power consumption
  ];

  # Load the driver
  services.xserver.videoDrivers = [ "modesetting" ];

  # OpenGL
  hardware.graphics = {
    enable = true;
    extraPackages = with pkgs; [
      intel-media-driver
      intel-vaapi-driver
      libva-vdpau-driver
      libvdpau-va-gl
      intel-compute-runtime
      level-zero
     intel-npu-driver
    ];
  };

  # Thermal and Noise Management
  services.thermald.enable = true;
  services.throttled.enable = false;
  # Disable audio power saving to prevent CS35L41_PUP_DONE_MASK -110 timeouts
  boot.extraModprobeConfig = ''
    options snd_hda_intel power_save=0
  '';

}
