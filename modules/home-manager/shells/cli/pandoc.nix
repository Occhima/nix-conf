{ config, ... }:
{
  flake.modules.homeManager.cli-core.imports = [ config.flake.modules.homeManager.pandoc ];

  flake.modules.homeManager.pandoc = {
    programs.pandoc = {
      enable = true;
      defaults = {
        metadata = {
          author = "Marco Occhialini";
        };
        citeproc = true;
      };
    };
  };
}
