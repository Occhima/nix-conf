{
  flake.modules.homeManager.niri =
    {
      config,
      lib,
      pkgs,
      ...
    }:
    let
      override = "${config.xdg.stateHome}/niri/gamemode.kdl";

      settings = pkgs.writeText "niri-gamemode.kdl" ''
        animations { off; }
        blur { off; }
        layout {
          gaps 0
          border { width 1; }
          shadow { off; }
        }
        window-rule {
          opacity 1.0
          geometry-corner-radius 0
        }
      '';

      gamemode = pkgs.writeShellApplication {
        name = "niri-gamemode";
        runtimeInputs = [ pkgs.libnotify ];
        text = ''
          if [ -e "${override}" ]; then
            rm "${override}"
            notify-send "Gamemode [OFF]"
          else
            install -Dm644 ${settings} "${override}"
            notify-send "Gamemode [ON]"
          fi
        '';
      };
    in
    {
      wayland.windowManager.niri = {
        extraConfig = ''
          include optional=true "${override}"
        '';

        settings.binds."Mod+G" = {
          _props = {
            repeat = false;
            hotkey-overlay-title = "Toggle gamemode";
          };
          spawn = lib.getExe gamemode;
        };
      };
    };
}
