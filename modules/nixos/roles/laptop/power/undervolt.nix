{
  flake.modules.nixos.laptop =
    {
      pkgs,
      config,
      ...
    }:
    {
      services.undervolt = {
        enable = config.hardware.cpu.intel.updateMicrocode or false;
        tempBat = 65;
        package = pkgs.undervolt;
      };
    };
}
