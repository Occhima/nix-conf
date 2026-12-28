{
  flake.modules.homeManager.niri =
    {
      osConfig ? { },
      lib,
      ...
    }:
    let
      monitors = osConfig.modules.hardware.monitors or { };
      primary = monitors.primaryMonitorName or "";
      displays = monitors.displays or { };

      transforms = [
        "normal"
        "90"
        "180"
        "270"
        "flipped"
        "flipped-90"
        "flipped-180"
        "flipped-270"
      ];

      mkOutput = name: d: {
        output = {
          _args = [ d.output ];
          inherit (d) scale;
          position._props = { inherit (d) x y; };
          mode =
            "${toString d.width}x${toString d.height}"
            + lib.optionalString (d.refreshRate != null) "@${toString d.refreshRate}";
          transform = lib.elemAt transforms d.transform;
        }
        // lib.optionalAttrs (!d.enable) { off = { }; }
        // lib.optionalAttrs (name == primary) { focus-at-startup = { }; };
      };
    in
    {
      wayland.windowManager.niri.settings._children = lib.mapAttrsToList mkOutput displays;
    };
}
