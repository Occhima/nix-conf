{
  flake.nixvimModules.default = {
    colorschemes.monokai-pro = {
      enable = true;
      settings = {
        devicons = true;
        filter = "classic";
        background_clear = [ "telescope" ];
        transparent_background = true;
      };
    };
  };
}
