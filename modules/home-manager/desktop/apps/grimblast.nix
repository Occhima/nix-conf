{ config, ... }:
let
  inherit (config.flake.lib.custom) hyprlandLib;
in
{
  flake.modules.homeManager.grimblast =
    {
      config,
      lib,
      pkgs,
      ...
    }:
    {
      config = lib.mkMerge [
        {
          home.packages = [ pkgs.grimblast ];

          programs.satty = {
            enable = true;
            settings = {
              general = {
                early-exit = true;
                copy-command = "wl-copy";
                save-after-copy = true;
                output-filename = "${config.xdg.userDirs.extraConfig.SCREENSHOTS}/satty-{ts}.png";
                annotation-size-factor = 2;
              };
            };
          };

          wayland.windowManager.hyprland.settings =
            hyprlandLib.mkBinds config.wayland.windowManager.hyprland.configType
              [
                {
                  key = "S";
                  dispatcher = "exec";
                  argument = "grimblast save area - | satty --filename -";
                  lua = hyprlandLib.luaExec "grimblast save area - | satty --filename -";
                }
              ];
        }
      ];
    };

  flake.modules.homeManager.niri = {
    # Niri owns capture, so this feature keeps the same muscle-memory keys
    # without trying to launch the Hyprland-only grimblast backend.
    wayland.windowManager.niri.settings.binds = {
      "Mod+S" = {
        _props = {
          repeat = false;
          hotkey-overlay-title = "Capture a region";
        };
        screenshot._props.show-pointer = false;
      };
      "Print" = {
        _props.repeat = false;
        screenshot._props.show-pointer = false;
      };
      "Ctrl+Print" = {
        _props.repeat = false;
        screenshot-screen._props.show-pointer = false;
      };
      "Alt+Print" = {
        _props.repeat = false;
        screenshot-window._props.show-pointer = false;
      };
    };
  };
}
