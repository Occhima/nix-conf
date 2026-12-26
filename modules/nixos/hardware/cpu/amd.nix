{
  flake.modules.nixos.cpu-amd = {
    hardware.cpu.amd.updateMicrocode = true;
    hardware.enableRedistributableFirmware = true;
    boot = {
      kernelParams = [
        "amd-pstate=active"
      ];
    };
  };
}
