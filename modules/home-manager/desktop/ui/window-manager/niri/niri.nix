{
  flake.modules.homeManager.niri.wayland.windowManager.niri = {
    enable = true;
    portalPackage = null;

    settings = {
      hotkey-overlay.skip-at-startup = { };
      prefer-no-csd = { };
    };
  };
}
