{ config, ... }:
{
  flake.modules.homeManager.cli-shell.imports = [ config.flake.modules.homeManager.zoxide ];

  flake.modules.homeManager.zoxide.programs.zoxide.enable = true;
}
