{
  flake.modules.homeManager.niri.services.blueman-applet = {
    enable = true;
    systemdTargets = [ "niri.service" ];
  };
}
