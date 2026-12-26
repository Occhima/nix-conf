{ config, ... }:
{
  flake.modules.homeManager.cli-git.imports = [ config.flake.modules.homeManager.gh ];

  flake.modules.homeManager.gh = { pkgs, ... }: {
    config = {
      programs.gh = {
        enable = true;

        extensions = [
          pkgs.gh-eco
          pkgs.gh-cal
        ];

        settings = {
          git_protocol = "https";
          prompt = "enabled";
          pager = "less";
        };
      };
    };
  };
}
