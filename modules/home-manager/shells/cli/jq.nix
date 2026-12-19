{ config, ... }:
{
  flake.modules.homeManager.cli-core.imports = [ config.flake.modules.homeManager.jq ];

  flake.modules.homeManager.jq = { pkgs, ... }: {
    home.packages = [
      pkgs.jq-lsp
      pkgs.jql
    ];
    programs.jq.enable = true;
    programs.jqp.enable = true;
  };
}
