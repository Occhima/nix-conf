{ config, ... }:
{
  flake.modules.nixos.environment.imports = [ config.flake.modules.nixos.environment-fonts ];

  flake.modules.nixos.environment-fonts = { pkgs, ... }: {
    fonts = {
      packages = with pkgs.nerd-fonts; [
        terminess-ttf
      ];

      fontconfig = {
        enable = true;
        antialias = true;
        hinting.enable = true;
      };

      fontDir = {
        enable = true;
        decompressFonts = true;
      };
    };
  };
}
