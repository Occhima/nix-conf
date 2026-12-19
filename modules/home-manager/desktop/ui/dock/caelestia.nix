{ inputs, ... }: {
  flake-file.inputs.caelestia-shell = {
    url = "github:caelestia-dots/shell";
    inputs.nixpkgs.follows = "nixpkgs";
  };

  flake.modules.homeManager.caelestia-dock = { inputs', ... }: {
    # Guernica styling for caelestia contributes to this same module from
    # the theme's targets/caelestia.nix, so it only applies when the dock is imported.
    imports = [ inputs.caelestia-shell.homeManagerModules.default ];

    programs.caelestia = {
      enable = true;
      package = inputs'.caelestia-shell.packages.default;
      systemd = {
        enable = true;
        target = "graphical-session.target";
      };

      cli.enable = true;
    };
  };
}
