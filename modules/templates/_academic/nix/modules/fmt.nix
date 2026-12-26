{ inputs, ... }: {
  imports = [ inputs.treefmt-nix.flakeModule ];
  perSystem = { config, ... }: {
    formatter = config.treefmt.programs.alejandra.package;
    treefmt = {
      flakeFormatter = true;
      flakeCheck = true;
      projectRootFile = "flake.nix";

      programs = {
        alejandra.enable = true;
        deadnix.enable = true;

        actionlint.enable = true;

        beautysh.enable = true;

        prettier.enable = true;
      };
    };
  };
}
