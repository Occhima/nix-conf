{
  flake.modules.homeManager.themes-guernica-ghostty = { config, ... }: {
    programs.ghostty.settings = {
      font-family = config.stylix.fonts.monospace.name;
      theme = "Monokai Soda";
      cursor-style-blink = true;
      cursor-style = "block";
      font-feature = "+liga";
    };
  };
}
