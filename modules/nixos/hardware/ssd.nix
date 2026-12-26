{
  flake.modules.nixos.ssd = {
    zramSwap.enable = true;
    boot.initrd.availableKernelModules = [ "nvme" ];
  };
}
