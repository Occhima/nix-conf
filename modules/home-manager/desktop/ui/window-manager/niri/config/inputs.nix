{
  flake.modules.homeManager.niri =
    {
      config,
      lib,
      osConfig ? { },
      ...
    }:
    let
      inherit (builtins) concatStringsSep;
      monitors = osConfig.modules.hardware.monitors or { };
      primary = monitors.primaryMonitorName or "";
      displays = monitors.displays or { };
      primaryOutput = displays.${primary}.output or "";
    in
    {
      wayland.windowManager.niri.settings.input = {
        focus-follows-mouse._props.max-scroll-amount = "10%";
        warp-mouse-to-focus = { };
        keyboard = {
          repeat-delay = 250;
          repeat-rate = 50;
          xkb = {
            inherit (config.home.keyboard) layout variant;
            options = concatStringsSep "," config.home.keyboard.options;
          };
        };

        mouse.accel-speed = -0.5;
        touchpad.tap = { };

        tablet = lib.mkIf (primaryOutput != "") {
          # Hyprland's tablet transform = 1 is a 90-degree clockwise rotation.
          calibration-matrix = [
            0.0
            (-1.0)
            1.0
            1.0
            0.0
            0.0
          ];
          map-to-output = primaryOutput;
        };
      };
    };
}
