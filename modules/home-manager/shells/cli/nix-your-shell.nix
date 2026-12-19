{ config, ... }:
{
  flake.modules.homeManager.cli-shell.imports = [ config.flake.modules.homeManager.nix-your-shell ];

  flake.modules.homeManager.nix-your-shell.programs.nix-your-shell.enable = true;
}
