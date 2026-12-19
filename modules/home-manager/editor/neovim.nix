{ inputs, ... }:
{
  flake.modules.homeManager.neovim = { self', ... }: {
    imports = [ inputs.nixvim.homeModules.nixvim ];
    home.packages = [ self'.packages.nvim ];
  };
}
