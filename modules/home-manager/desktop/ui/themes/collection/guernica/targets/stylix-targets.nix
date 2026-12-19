{ lib, ... }:
let
  manual = [
    "emacs"
    "ghostty"
    "kitty"
    "mako"
    "nixvim"
    "qutebrowser"
    "river"
    "rofi"
    "spicetify"
    "zen-browser"
  ];
in
{
  flake.modules.homeManager.themes-guernica.stylix.targets =
    lib.genAttrs manual (_: {
      enable = false;
    })
    // {
      waybar = {
        enable = false;
        addCss = false;
        enableCenterBackColors = false;
        enableLeftBackColors = false;
        enableRightBackColors = false;
      };

      foliate = {
        enable = true;
        colors.enable = true;
      };
      gtk = {
        enable = true;
        flatpakSupport.enable = true;
      };
      qt.enable = true;
      vscode.enable = true;
      zellij.enable = true;
    };
}
