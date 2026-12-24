{
  nixpkgs.allowedUnfree = [
    "dropbox"
    "firefox-bin"
    "firefox-bin-unwrapped"
  ];

  flake.modules.homeManager.dropbox =
    {
      config,
      lib,
      pkgs,
      ...
    }:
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
      home.activation.dropboxIgnore = lib.hm.dag.entryAfter [ "writeBoundary" ] ''
        if [ -d "$HOME/Dropbox" ]; then
          run install -m 644 ${ignoreRules} "$HOME/Dropbox/rules.dropboxignore"
        fi
      '';

      services.dropbox.enable = true;

      # The module runs the daemon in ~/.dropbox-hm, which would ignore the existing ~/Dropbox.
      systemd.user.services.dropbox.Service = {
        Environment = lib.mkForce [ "DISPLAY=" ];
        PIDFile = lib.mkForce "${config.home.homeDirectory}/.dropbox/dropbox.pid";
      };
    };
}
