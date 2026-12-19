{ config, ... }:
{
  flake.modules.homeManager.cli-core.imports = [ config.flake.modules.homeManager.ripgrep ];

  flake.modules.homeManager.ripgrep = {
    programs.ripgrep = {
      enable = true;
      arguments = [
        "--smart-case"
        "--hidden"
        "--glob=!.git/*"
      ];
    };

    home.shellAliases = {
      rg = "rg --pretty";
      rgf = "rg --files | rg";
    };
  };
}
