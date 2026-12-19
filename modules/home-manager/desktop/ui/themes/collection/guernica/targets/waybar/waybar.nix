{ config, ... }:
let
  inherit (config.flake.lib.custom) themeLib;
  inherit (config.flake.lib.guernica) waybarModules mkWaybarDefault mkWaybarCompact;
in
{
  flake.modules.homeManager.themes-guernica-waybar =
    { config, lib, ... }:
    let
      mkWaybar = themeLib.forVariant config {
        default = mkWaybarDefault;
        compact = mkWaybarCompact;
      };
    in
    {
      programs.waybar = mkWaybar {
        inherit lib config waybarModules;
        # Prefer Hyprland if both compositors share this home.
        uiCfg.windowManager =
          if config.wayland.windowManager.hyprland.enable or false then "hyprland" else "niri";
      };
    };
}
