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
        extraCss = builtins.readFile ./gtk.css;
      };
      qt.enable = true;
      vscode.enable = true;
      zellij.enable = true;
    };

  flake.modules.homeManager.themes-guernica.dconf.settings."org/gtk/settings/file-chooser" = {
    show-size-column = false;
    show-type-column = false;
  };
}
