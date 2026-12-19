{ config, ... }:
{
  flake.modules.homeManager.cli-shell.imports = [ config.flake.modules.homeManager.pay-respects ];

  flake.modules.homeManager.pay-respects.programs.pay-respects.enable = true;
}
