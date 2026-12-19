{ lib, ... }:
{
  flake.lib.custom.themeLib = {
    isVariant = config: variantName: config.modules.desktop.ui.themes.variant == variantName;

    forVariant =
      config: variants: variants.${config.modules.desktop.ui.themes.variant} or variants.default;

    # Blend two six-digit hex colors with weight / steps of the first color.
    mixColors =
      steps: left: right: weight:
      let
        blend =
          offset:
          let
            channel = color: lib.fromHexString (builtins.substring offset 2 (lib.removePrefix "#" color));
            value = (channel left * weight + channel right * (steps - weight)) / steps;
          in
          lib.toLower (lib.fixedWidthString 2 "0" (lib.toHexString value));
      in
      "#"
      + lib.concatMapStrings blend [
        0
        2
        4
      ];
  };
}
