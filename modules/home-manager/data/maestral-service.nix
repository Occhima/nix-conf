# Maestral systemd user service. Importing this module activates the service;
# the plain `maestral` module only ships the binaries.
{
  flake.modules.homeManager.maestral-service =
    { pkgs, lib, ... }:
    let
      mignore = pkgs.writeText "mignore" ''
        .venv/
        .direnv/
        node_modules/
        __pycache__/
        .pytest_cache/
        .ruff_cache/
        .mypy_cache/
        .codegraph/
        result
        result-*
        **/projects/thesis/data/
        **/projects/thesis/artifacts/
      '';
    in
    {
      home.activation.maestralMignore = lib.hm.dag.entryAfter [ "writeBoundary" ] ''
        if [ -d "$HOME/Dropbox" ]; then
          run install -m 644 ${mignore} "$HOME/Dropbox/.mignore"
        fi
      '';

      services.mako.settings =
        lib.genAttrs
          [
            "app-name~=\".*[Mm]aestral.*\" summary=\"Sync error\""
            "desktop-entry=maestral summary=\"Sync error\""
            "summary=\"Sync error\" body~=\"^Could not upload\""
          ]
          (_: {
            on-notify = "dismiss --no-history";
          });

      systemd.user.services.maestral = {
        Unit = rec {
          Description = "Maestral - a open-source Dropbox client";
          After = [ "graphical-session.target" ];
          Requires = After;
        };

        Service = {
          Type = "notify";
          ExecStart = "${pkgs.maestral}/bin/maestral start --foreground";
          ExecStop = "${pkgs.maestral}/bin/maestral stop";
          Nice = 10;
          Restart = "on-failure";
          RestartSec = "5s";
        };

        Install.WantedBy = [ "graphical-session.target" ];
      };
    };
}
