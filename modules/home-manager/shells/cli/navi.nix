{ config, ... }:
{
  flake.modules.homeManager.cli-shell.imports = [ config.flake.modules.homeManager.navi ];

  flake.modules.homeManager.navi.programs.navi.enable = true;
}
