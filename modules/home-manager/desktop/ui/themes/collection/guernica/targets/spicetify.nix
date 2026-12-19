{
  flake.modules.homeManager.themes-guernica-spicetify = { inputs', ... }: {
    programs.spicetify.theme = inputs'.spicetify-nix.legacyPackages.themes.text;
  };
}
