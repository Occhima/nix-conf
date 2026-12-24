{
  flake.modules.homeManager.prompt-starship =
    { pkgs, ... }:
    {
      programs.starship = {
        package = pkgs.starship;
        enable = true;

        presets = [ "jetpack" ];
        settings = {
          format = "$directory$git_branch$git_commit$git_state$git_status $nix_shell$fill$all$git_metrics$time$line_break$character";
          right_format = "";
          command_timeout = 2000;
          scan_timeout = 2000;
        };
      };
    };
}
