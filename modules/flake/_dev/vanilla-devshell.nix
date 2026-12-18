{
  perSystem =
    {
      config,
      lib,
      pkgs,
      inputs',
      self',
      ...
    }:
    let
      inherit (self'.packages) install-tools;
      nixConfig = builtins.toFile "nix.conf" ''
        warn-dirty = false
        http2 = true
        experimental-features = nix-command flakes ${
          if pkgs.stdenv.hostPlatform.isLinux then "pipe-operator" else "pipe-operators"
        }
        use-xdg-base-directories = true
      '';
      nix-unit = inputs'.nix-unit.packages.default;
      deploy-rs = inputs'.deploy-rs.packages.deploy-rs;
      nix-search-tv = inputs'.nix-search-tv.packages.default;
    in
    {
      devShells = {
        default = config.devShells.flake-devshell;
        flake-devshell = pkgs.mkShell {
          name = "nixos-config-dev";
          inputsFrom = [ config.treefmt.build.devShell ];
          nativeBuildInputs = [ config.agenix-rekey.package ];

          # Env
          NIX_USER_CONF_FILES = "${nixConfig}";
          AGENIX_REKEY_ADD_TO_GIT = true;
          FLAKE = ".";
          NH_FLAKE = ".";
          NH_OS_FLAKE = ".";

          #
          buildInputs =
            with pkgs;
            [
              direnv
              nil
              nix-output-monitor
              (if stdenv.hostPlatform.isLinux then lixPackageSets.stable.lix else nix)
              nh
              hub
              onefetch
              just
              nix-unit
              config.formatter
              install-tools

              # custom tv program
              (writeShellApplication {
                name = "tv";
                runtimeInputs = [
                  nix-search-tv
                  fzf
                ];
                text = ''
                  # same pipeline you had in the alias
                  nix-search-tv print | fzf --preview 'nix-search-tv preview {}' --scheme history
                '';
              })

              (writeShellApplication {
                name = "test-nyxt";
                runtimeInputs = [ git ];
                text = ''
                  root="''${PRJ_ROOT:-$(git rev-parse --show-toplevel)}"
                  exec ${lib.getExe self'.packages.nyxt-dev} \
                    --config "$root/modules/home-manager/desktop/browser/nyxt/config/config.lisp" \
                    --socket "''${XDG_RUNTIME_DIR:-/tmp}/nyxt-dev.socket" \
                    "$@"
                '';
              })
            ]
            ++ lib.lists.optionals pkgs.stdenv.hostPlatform.isLinux [ deploy-rs ];
          shellHook = ''
            ${config.pre-commit.installationScript}
          '';
        };
      };
    };
}
