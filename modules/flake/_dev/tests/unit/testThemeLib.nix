{ lib, ... }:
let
  inherit (lib.custom) themeLib;

  mkMockConfig = variant: {
    modules.desktop.ui.themes = {
      inherit variant;
    };
  };
in
{
  "mixColors preserves channel order and pads dark values" = {
    expr = themeLib.mixColors 8 "10ff00" "0000ff" 4;
    expected = "#087f7f";
  };

  "mixColors treats percentage weights as a share of the first color" = {
    expr = themeLib.mixColors 100 "f8f8f8" "141818" 14;
    expected = "#333737";
  };

  "isVariant matches the configured variant" = {
    expr = themeLib.isVariant (mkMockConfig "compact") "compact";
    expected = true;
  };

  "isVariant rejects other variants" = {
    expr = themeLib.isVariant (mkMockConfig "default") "compact";
    expected = false;
  };

  "forVariant picks the configured variant" = {
    expr = themeLib.forVariant (mkMockConfig "compact") {
      default = "a";
      compact = "b";
    };
    expected = "b";
  };

  "forVariant falls back to default when a variant is not provided" = {
    expr = themeLib.forVariant (mkMockConfig "compact") {
      default = "a";
    };
    expected = "a";
  };
}
