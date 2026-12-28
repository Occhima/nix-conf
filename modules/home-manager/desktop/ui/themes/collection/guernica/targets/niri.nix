{
  flake.modules.homeManager.themes-guernica-niri =
    {
      config,
      lib,
      pkgs,
      ...
    }:
    let
      colors = config.lib.stylix.colors.withHashtag;
    in
    {
      home.packages = [ pkgs.swaybg ];

      systemd.user.services.niri-wallpaper = {
        Unit = {
          Description = "Guernica wallpaper for Niri";
          After = [ "niri.service" ];
          PartOf = [ "niri.service" ];
        };
        Service = {
          ExecStart = "${lib.getExe pkgs.swaybg} --mode fill --image ${config.stylix.image}";
          Restart = "on-failure";
        };
        Install.WantedBy = [ "niri.service" ];
      };

      wayland.windowManager.niri.settings = {
        cursor = {
          xcursor-theme = config.stylix.cursor.name;
          xcursor-size = config.stylix.cursor.size;
          hide-when-typing = { };
        };

        overview = {
          workspace-shadow.off = { };
          backdrop-color = colors.base00;
        };

        blur = {
          passes = 3;
          offset = 4;
          noise = 0.1;
        };

        animations = {
          window-open = {
            duration-ms = 300;
            curve = [
              "cubic-bezier"
              0.05
              0.9
              0.1
              1.0
            ];
          };
          window-close = {
            duration-ms = 200;
            curve = "ease-out-quad";
          };
        };

        recent-windows.highlight = {
          active-color = colors.base0D;
          urgent-color = colors.base08;
          corner-radius = 5;
        };

        layer-rule = {
          match._props.namespace = "^wallpaper$";
          place-within-backdrop = true;
        };

        layout = {
          background-color = "transparent";
          focus-ring.off = { };
          border = {
            width = 4;
            active-color = colors.base0D;
            inactive-color = colors.base03;
          };
          shadow = {
            on = { };
            softness = 30;
            spread = 5;
            offset._props = {
              x = 0;
              y = 5;
            };
          };
          preset-column-widths._children = [
            { proportion = 0.25; }
            { proportion = 0.5; }
            { proportion = 0.75; }
            { proportion = 1.0; }
          ];
          default-column-width.proportion = 0.5;

          gaps = 20;

          tab-indicator = {
            hide-when-single-tab = { };
            place-within-column = { };
            position = "left";
            corner-radius = 20;
            gap = -12;
            gaps-between-tabs = 10;
            width = 4;
            length._props.total-proportion = 0.1;
          };
        };

        _children = [
          {
            window-rule = {
              geometry-corner-radius = 5;
              clip-to-geometry = true;
              draw-border-with-background = false;
              opacity = 0.7;
              background-effect.blur = true;
            };
          }
          {
            window-rule = {
              match._props.is-focused = true;
              opacity = 0.9;
            };
          }
        ];
      };
    };
}
