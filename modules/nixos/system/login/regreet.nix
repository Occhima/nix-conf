{ config, ... }:
let
  inherit (config.flake.lib.guernica) colors;
in
{
  flake.modules.nixos.login-regreet = { pkgs, ... }: {
    services.displayManager.regreet = {
      enable = true;

      font = {
        package = pkgs.ioskeley-mono.nf;
        name = "IoskeleyMono Nerd Font Mono";
        size = 12;
      };

      settings = {
        background = {
          path = "${pkgs.nixos-artwork.wallpapers.nineish-dark-gray.gnomeFilePath}";
          fit = "Cover";
        };
        appearance.greeting_msg = "Welcome back";
        GTK.application_prefer_dark_theme = true;
        widget.clock.format = "%a %H:%M";
      };

      extraCss = ''
        window {
          background: transparent;
        }

        entry, button {
          color: ${colors.base05};
          background-color: color-mix(in srgb, ${colors.base00} 85%, transparent);
          border-radius: 12px;
        }

        entry {
          padding: 8px;
        }

        button:hover {
          background-color: ${colors.base0C};
          color: ${colors.base00};
        }
      '';
    };
  };
}
