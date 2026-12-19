{ config, ... }:
{
  flake.modules.homeManager.themes-guernica.imports = [
    config.flake.modules.homeManager.themes-stylix
  ];
}
