{
  flake.modules.homeManager.prompt-starship =
    {
      lib,
      pkgs,
      ...
    }:
    let
      inherit (lib) importTOML;
    in
    {
      config = {
        programs.starship = {
          package = pkgs.starship;
          enable = true;
          presets = [ "nerd-font-symbols" ];
          settings = importTOML ./starship.toml;
        };
      };
    };
}
