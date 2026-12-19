{
  flake.modules.nixos.gpu-nvidia-compute = {
    # NixOS selects the NVIDIA module here even when X is disabled.
    services.xserver.videoDrivers = [ "nvidia" ];
    hardware.graphics.enable = true;
    hardware.nvidia = {
      open = true;
      nvidiaSettings = false;
    };
  };
}
