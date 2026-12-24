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
          # rage refuses to encrypt to, or decrypt from, classical recipients.
          sessionVariables.AGE_PQC_REQUIRED = "YES";
          shellAliases = {
            pass = "passage";
          };
        };
      };
    };
}
