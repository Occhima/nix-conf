{
  flake.modules.nixos.graphical = {
    programs = {
      # we need dconf to interact with gtk
      dconf.enable = true;

      seahorse.enable = false;

      nm-applet.enable = true;
    };
  };
}
