{
  flake.nixvimModules.default = {
    plugins.telescope = {
      enable = true;
      extensions = {
        fzf-native.enable = true;
        media-files.enable = true;
      };
    };
  };
}
