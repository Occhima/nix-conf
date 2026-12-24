{
  nixpkgs.allowedUnfree = [
    "dropbox"
    "firefox-bin"
    "firefox-bin-unwrapped"
  ];

  flake.modules.homeManager.dropbox =
    { pkgs, lib, ... }:
    let
      ignoreRules = pkgs.writeText "rules.dropboxignore" ''
        **/.venv/
        **/.direnv/
        **/node_modules/
        **/__pycache__/
        **/.pytest_cache/
        **/.ruff_cache/
        **/.mypy_cache/
        **/.codegraph/
        **/result
        **/result-*
      '';
    in
    {
      # Only the CLI: pkgs.dropbox ships a daemon with the same binary name.
      home.packages = [ pkgs.dropbox-cli ];

      home.activation.dropboxIgnore = lib.hm.dag.entryAfter [ "writeBoundary" ] ''
        if [ -d "$HOME/Dropbox" ]; then
          run install -m 644 ${ignoreRules} "$HOME/Dropbox/rules.dropboxignore"
        fi
      '';

      # Home Manager's services.dropbox syncs into ~/.dropbox-hm, not ~/Dropbox.
      systemd.user.services.dropbox = {
        Unit = rec {
          Description = "Dropbox";
          After = [ "graphical-session.target" ];
          Requires = After;
        };

        Service = {
          # Without a display the daemon prints the account link URL instead of opening a window.
          Environment = [ "DISPLAY=" ];
          ExecStart = "${pkgs.dropbox}/bin/dropbox";
          Nice = 10;
          Restart = "on-failure";
          RestartSec = "5s";
        };

        Install.WantedBy = [ "graphical-session.target" ];
      };
    };
}
