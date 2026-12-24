{
  flake.modules.homeManager.password-store =
    {
      config,
      pkgs,
      lib,
      ...
    }:
    let
      inherit (lib) getExe;
      agePackage = pkgs.rage;
      passageRoot = "${config.xdg.configHome}/secrets";
    in
    {
      config = {
        programs.password-store = {
          enable = true;
          package = pkgs.passage;
          settings = {
            PASSAGE_DIR = "${passageRoot}/store";
            PASSAGE_AGE = getExe agePackage;
            PASSAGE_IDENTITIES_FILE = "${passageRoot}/identities";
            PASSAGE_RECIPIENTS_FILE = "${passageRoot}/store/.age-recipients";
          };
        };

        home = {
          shellAliases = {
            pass = "passage";
            pass-usbc = "PASSAGE_IDENTITIES_FILE=${config.home.homeDirectory}/pq-keys/B.identity passage";
          };
        };
      };
    };
}
