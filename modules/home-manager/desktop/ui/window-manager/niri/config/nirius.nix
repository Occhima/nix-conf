{
  flake.modules.homeManager.niri =
    { lib, pkgs, ... }:
    let
      nirius = lib.getExe' pkgs.nirius "nirius";
    in
    {
      home.packages = [ pkgs.nirius ];

      systemd.user.services.niriusd = {
        Unit = {
          Description = "Nirius daemon for Niri";
          After = [ "niri.service" ];
          PartOf = [ "niri.service" ];
        };
        Service = {
          ExecStart = lib.getExe' pkgs.nirius "niriusd";
          Restart = "on-failure";
        };
        Install.WantedBy = [ "niri.service" ];
      };

      wayland.windowManager.niri.settings.binds = {
        "Mod+A" = {
          _props.hotkey-overlay-title = "Show or hide the scratchpad";
          spawn = [
            nirius
            "scratchpad-show"
          ];
        };
        "Mod+Shift+A" = {
          _props = {
            repeat = false;
            hotkey-overlay-title = "Send window to the scratchpad";
          };
          spawn = [
            nirius
            "scratchpad-toggle"
          ];
        };
        "Mod+Y" = {
          _props = {
            repeat = false;
            hotkey-overlay-title = "Pin window to every workspace";
          };
          spawn = [
            nirius
            "toggle-follow-mode"
          ];
        };
      };
    };
}
