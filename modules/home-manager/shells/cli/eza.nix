{ config, ... }:
{
  flake.modules.homeManager.cli-core.imports = [ config.flake.modules.homeManager.eza ];

  flake.modules.homeManager.eza = {
    programs.eza = {
      enable = true;
      icons = "auto";

      extraOptions = [
        "--group"
        "--header"
        "--group-directories-first"
        "--time-style=long-iso"
      ];
    };

    home.shellAliases = {
      l = "eza -l";
      la = "eza -la";
      lt = "eza --tree";
      ll = "eza -la --git";
    };
  };
}
