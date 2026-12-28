{
  flake.modules.homeManager.niri.wayland.windowManager.niri.settings._children = [
    {
      window-rule = {
        match._props.title = "^Picture-in-Picture$";
        open-floating = true;
        open-focused = false;
        default-floating-position._props = {
          x = 20;
          y = 20;
          relative-to = "bottom-right";
        };
      };
    }
    {
      window-rule = {
        match._props = {
          app-id = "steam";
          title = "^notificationtoasts_\\d+_desktop$";
        };
        open-focused = false;
        default-floating-position._props = {
          x = 10;
          y = 10;
          relative-to = "bottom-right";
        };
      };
    }
    {
      window-rule = {
        match._props.app-id = "blueman-manager";
        open-floating = true;
      };
    }
  ];
}
