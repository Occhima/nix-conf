{ config, ... }:
{
  flake.modules.homeManager.cli-core.imports = [ config.flake.modules.homeManager.bat ];

  flake.modules.homeManager.bat = {
    programs.bat = {
      enable = true;

      config = {
        pager = "less -FR";
        color = "always";
        style = "plain";
      };
    };

    home.shellAliases.cat = "bat";
  };
}
