{ config, ... }:
{
  flake.modules.homeManager.cli-shell.imports = [ config.flake.modules.homeManager.atuin ];

  flake.modules.homeManager.atuin = {
    programs.atuin = {
      enable = true;

      flags = [
        "--disable-up-arrow"
      ];

      settings = {
        show_preview = true;
        inline_height = 30;
        style = "compact";
        update_check = false;
        sync_frequency = "5m";
      };
    };
  };
}
