{
  den,
  hm,
  lib,
  ...
}:
let
  targets = {
    anyrun = "anyrun";
    kitty = "terminal-kitty";
    ghostty = "terminal-ghostty";
    rofi = "rofi";
    mako = "mako-notifier";
    hyprlock = "hyprlock";
    wlogout = "wlogout";
    zellij = "zellij";
    opencode = "opencode";
    waybar = "waybar-dock";
    foliate = "foliate";
    nyxt = "browser-nyxt";
    hyprland = "hyprland";
    zen = "browser-zen-beta";
    calibre = "calibre";
    spicetify = "spotify";
    qutebrowser = "browser-qutebrowser";
    niri = "niri";
    caelestia = "caelestia-dock";
    firefox = "browser-firefox";
  };

  forApp =
    target: name:
    let
      app = den.aspects.${name} or (hm name);
    in
    den.lib.policy.when ({ user, ... }: user.hasAspect app) (hm "themes-guernica-${target}");
in
{
  den.aspects.guernica.includes = [
    (hm "themes-guernica")
    (hm "themes-guernica-quickshell-ukishima")
  ]
  ++ lib.mapAttrsToList forApp targets;
}
