{
  flake.modules.nixos.gpu-intel =
    {
      pkgs,
      ...
    }:
    {
      boot.initrd.kernelModules = [ "i915" ];

      # Enable modesetting since this is recommended for Intel GPUs
      services.xserver.videoDrivers = [ "modesetting" ];

      hardware.graphics = {
        enable = true;
        enable32Bit = true;

        extraPackages = [
          pkgs.libva-vdpau-driver
          pkgs.intel-media-driver
          (pkgs.intel-vaapi-driver.override { enableHybridCodec = true; })
        ];

        extraPackages32 = [
          pkgs.pkgsi686Linux.libva-vdpau-driver
          pkgs.pkgsi686Linux.intel-media-driver
          (pkgs.pkgsi686Linux.intel-vaapi-driver.override { enableHybridCodec = true; })
        ];
      };

      environment.systemPackages = with pkgs; [
        intel-gpu-tools
        vulkan-tools
        vulkan-loader
        vulkan-validation-layers
        libva
        libva-utils
        mesa
      ];

      environment.variables = {
        VDPAU_DRIVER = "va_gl";
      };
    };
}
