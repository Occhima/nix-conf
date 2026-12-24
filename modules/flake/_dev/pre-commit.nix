{ inputs, ... }: {
  imports = [ inputs.git-hooks.flakeModule ];

  perSystem =
    {
      config,
      pkgs,
      lib,
      ...
    }:
    {
      pre-commit = {
        check.enable = true;
        settings = {
          excludes = [
            "^_sources/.*.nix$"
            "\\.age$"
          ];

          hooks = {
            # deadnix runs in treefmt (single implementation, CI gate via
            # the treefmt check) — not duplicated here.
            deadnix = {
              enable = false;
            };

            alejandra = {
              enable = false;
            };

            convco = {
              enable = true;
            };

            statix = {
              enable = false;
              package = pkgs.statix;
              excludes = [
              ];
              # FIXME: https://github.com/cachix/git-hooks.nix/issues/288
              settings.ignore = [ "_sources*" ];
            };

            nixfmt-rfc-style = {
              enable = false;
              package = pkgs.nixfmt-rfc-style;
              excludes = [
                # "modules"
                # "hosts"
                # "home"
              ];
            };

            treefmt = {
              enable = true;
              package = config.treefmt.build.wrapper;
            };

            # Needs network and a GitGuardian login, so it must stay out of the
            # pre-commit stage, which `nix flake check` runs in the sandbox.
            ggshield = {
              enable = true;
              name = "ggshield";
              package = pkgs.ggshield;
              entry = "${lib.getExe pkgs.ggshield} secret scan pre-push";
              pass_filenames = false;
              stages = [ "pre-push" ];
            };

            commitzen.enable = false;
            actionlint.enable = true;

            # basic commit checks
            check-added-large-files.enable = false;
            check-case-conflicts.enable = true;
            check-executables-have-shebangs.enable = true;
            check-shebang-scripts-are-executable.enable = false; # many of the scripts in the config aren't executable because they don't need to be.
            check-merge-conflicts.enable = true;
            detect-private-keys.enable = true;
            fix-byte-order-marker.enable = true;
            mixed-line-endings.enable = true;
            trim-trailing-whitespace.enable = true;
            end-of-file-fixer.enable = true;
          };
        };
      };
    };
}
