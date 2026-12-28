{
  flake.modules.homeManager.terminal-ghostty = {
    config = {
      programs.ghostty = {
        enable = true;
        # Mirror kitty's defaults so switching terminals keeps the same look.
        settings = {
          font-size = 11;
          window-padding-x = 0;
          window-padding-y = 0;
          window-decoration = false;
          gtk-titlebar = false;
          gtk-tabs-location = "bottom";
          mouse-hide-while-typing = true;
          confirm-close-surface = false;
          background-blur = true;
        };
      };
      home.sessionVariables.TERMINAL = "ghostty";
      modules.desktop.terminal.active = "ghostty";

      home.sessionVariables = {
        # So special characters for us-intl keyboard like: '~'
        GTK_IM_MODULE = "simple";
      };
    };
  };

  flake.modules.homeManager.niri = {
    wayland.windowManager.niri.settings.binds."Mod+Q" = {
      _props = {
        repeat = false;
        hotkey-overlay-title = "Open Ghostty";
      };
      spawn = "ghostty";
    };
  };
}
