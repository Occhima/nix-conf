{
  flake.modules.nixos.gpu-amd = { pkgs, ... }: {
    services.xserver.videoDrivers = [ "amdgpu" ];

    boot = {
      kernelModules = [ "amdgpu" ];
      initrd.kernelModules = [ "amdgpu" ];
    };

    hardware.graphics = {
      enable = true;

      extraPackages = [
        pkgs.rocmPackages.clr
        pkgs.rocmPackages.clr.icd
      ];
    };

    environment.systemPackages = with pkgs; [
      vulkan-tools
      vulkan-loader
      vulkan-validation-layers
      libva
      libva-utils
      mesa
    ];
  };
}
