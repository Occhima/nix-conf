{ lib, ... }:
let
  # Polykai by Adam Graham, https://github.com/adamgraham/polykai
  palette = {
    base00 = "141818"; # background
    base01 = "1e2424";
    base02 = "3c4848";
    base03 = "909090";
    base04 = "909090";
    base05 = "f8f8f8"; # foreground
    base06 = "f8f8f8";
    base07 = "f8f8f8";
    base08 = "ffb000";
    base09 = "6080ff";
    base0A = "a0ff20";
    base0B = "ffe080";
    base0C = "c080ff";
    base0D = "40c4ff";
    base0E = "ff0060";
    base0F = "ff0060";
  };
in
{
  # System greeters run before the Home Manager session.
  flake.lib.guernica.colors = lib.mapAttrs (_: value: "#${value}") palette;

  flake.modules.homeManager.themes-guernica.stylix.base16Scheme = {
    name = "polykai";
    author = "Adam Graham (https://github.com/adamgraham)";
    inherit palette;
  };
}
