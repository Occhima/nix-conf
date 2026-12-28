{ config, ... }:
let
  inherit (config.flake.lib.custom) hyprlandLib;
in
{
  flake.modules.homeManager.hyprlock =
    {
      config,
      lib,
      ...
    }:
    {
      config = lib.mkMerge [
        {
          assertions = [
            {
              assertion = config.programs.hyprlock.enable != config.programs.swaylock.enable;
              message = "exactly one screen locker must be enabled (hyprlock or swaylock)";
            }
          ];

          programs.hyprlock = {
            enable = true;
            settings.general = {
              no_fade_in = true;
              no_fade_out = true;
              hide_cursor = false;
              grace = 0;
              disable_loading_bar = true;
            };
          };

          services.hypridle = {
            enable = true;
            settings.general = {
              lock_cmd = "pidof hyprlock || hyprlock";
              before_sleep_cmd = "loginctl lock-session";
              after_sleep_cmd = "hyprctl dispatch dpms on || niri msg action power-on-monitors";
            };
          };

          wayland.windowManager.hyprland.settings =
            hyprlandLib.mkBinds config.wayland.windowManager.hyprland.configType
              [
                {
                  key = "L";
                  dispatcher = "exec";
                  argument = "hyprlock";
                  lua = hyprlandLib.luaExec "hyprlock";
                }
              ];
        }
      ];
    };

  flake.modules.homeManager.niri = {
    wayland.windowManager.niri.settings.binds."Mod+L" = {
      _props = {
        repeat = false;
        hotkey-overlay-title = "Lock session";
      };
      spawn = "hyprlock";
    };
  };
}
