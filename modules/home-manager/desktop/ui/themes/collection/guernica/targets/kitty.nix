{
  flake.modules.homeManager.themes-guernica-kitty = { config, ... }: {
    programs.kitty = {
      font.name = config.stylix.fonts.monospace.name;
      themeFile = "Monokai_Soda";
    };
  };
}
