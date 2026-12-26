{ config, ... }:
{
  flake.modules.homeManager.cli-core.imports = [ config.flake.modules.homeManager.fzf ];

  flake.modules.homeManager.fzf = { pkgs, ... }: {
    programs.fzf = {
      enable = true;

      defaultOptions = [
        "--height 40%"
        "--layout=reverse"
        "--border"
        "--inline-info"
      ];

      # Atuin (sourced after fzf) owns Ctrl-R; disable fzf's history widget.
      historyWidget.command = "";

      fileWidget.options = [
        "--preview '${pkgs.bat}/bin/bat --color=always --style=numbers --line-range=:500 {}'"
      ];

      changeDirWidget.options = [
        "--preview '${pkgs.eza}/bin/eza --tree --level=2 --color=always {}'"
      ];
    };
  };
}
