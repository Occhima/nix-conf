{ config, inputs, ... }:
let
  inherit (config.flake.lib.guernica) assets colors;
  screen = {
    # SilentSDDM copies backgrounds under their original file names.
    background = builtins.baseNameOf (toString assets.wallpaper);
    blur = 16;
    brightness = -0.15;
  };
  menuButton = {
    background-color = colors.base00;
    background-opacity = 0.85;
    content-color = colors.base05;
    active-background-color = colors.base0C;
    active-content-color = colors.base00;
  };
in
{
  flake-file.inputs.silentSDDM = {
    url = "github:uiriansan/SilentSDDM";
    inputs.nixpkgs.follows = "nixpkgs";
  };

  flake.modules.nixos.login-silentsddm = {
    imports = [ inputs.silentSDDM.nixosModules.default ];

    programs.silentSDDM = {
      enable = true;
      theme = "default";
      backgrounds.guernica = assets.wallpaper;

      settings = {
        LoginScreen = screen;
        LockScreen = screen;
        "LoginScreen.LoginArea.Avatar" = {
          active-border-color = colors.base0C;
          inactive-border-color = colors.base02;
        };
        "LoginScreen.LoginArea.Username".color = colors.base05;
        "LoginScreen.LoginArea.PasswordInput" = {
          content-color = colors.base05;
          background-color = colors.base00;
          background-opacity = 0.85;
          border-color = colors.base02;
          border-radius-left = 12;
          border-radius-right = 12;
          width = 280;
        };
        "LoginScreen.LoginArea.LoginButton" = {
          background-color = colors.base00;
          background-opacity = 0.85;
          active-background-color = colors.base0C;
          active-background-opacity = 0.9;
          content-color = colors.base05;
          active-content-color = colors.base00;
          border-color = colors.base02;
          border-radius-left = 12;
          border-radius-right = 12;
        };
        "LoginScreen.LoginArea.WarningMessage" = {
          normal-color = colors.base03;
          warning-color = colors.base08;
          error-color = colors.base0E;
        };
        "LoginScreen.MenuArea.Popups" = {
          background-color = colors.base00;
          background-opacity = 0.9;
          content-color = colors.base05;
          active-option-background-color = colors.base0C;
          active-option-background-opacity = 1.0;
          active-content-color = colors.base00;
          border-color = colors.base02;
          border-size = 1;
        };
        "LoginScreen.MenuArea.Session" = menuButton;
        "LoginScreen.MenuArea.Power" = menuButton;
        "LoginScreen.MenuArea.Keyboard" = menuButton;
        "LoginScreen.VirtualKeyboard" = {
          background-color = colors.base00;
          background-opacity = 0.9;
          key-color = colors.base01;
          key-opacity = 0.9;
          key-content-color = colors.base05;
          key-active-background-color = colors.base0C;
          selection-background-color = colors.base0C;
          primary-color = colors.base00;
          border-color = colors.base02;
        };
      };
    };
  };
}
