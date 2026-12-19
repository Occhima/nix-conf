{ config, ... }:
{
  flake.modules.nixos.environment.imports = [ config.flake.modules.nixos.environment-console ];

  flake.modules.nixos.environment-console =
    {
      lib,
      pkgs,
      ...
    }:
    {
      console = {
        enable = lib.modules.mkDefault true;
        earlySetup = true;
        font = "${pkgs.terminus_font}/share/consolefonts/ter-d18n.psf.gz";
      };
    };
}
