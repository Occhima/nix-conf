{
  flake.modules.homeManager.themes-guernica-calibre =
    { config, lib, ... }:
    let
      colors = config.lib.stylix.colors;
      fonts = config.stylix.fonts;
      inherit (colors) withHashtag;
      rgb =
        name:
        map (c: lib.toInt colors."${name}-rgb-${c}") [
          "r"
          "g"
          "b"
        ];
    in
    {
      modules.desktop.apps.calibre.iconColor = withHashtag.base05;

      modules.desktop.apps.calibre.gui = {
        color_palette = "dark";
        dark_palette_name = "guernica";
        dark_palettes.guernica = {
          Window = withHashtag.base00;
          Base = withHashtag.base00;
          AlternateBase = withHashtag.base01;
          Button = withHashtag.base01;
          ToolTipBase = withHashtag.base01;
          Highlight = withHashtag.base02;
          Accent = withHashtag.base0E;
          Link = withHashtag.base0D;
          LinkVisited = withHashtag.base0C;
          WindowText = withHashtag.base05;
          Text = withHashtag.base05;
          ButtonText = withHashtag.base05;
          ToolTipText = withHashtag.base05;
          HighlightedText = withHashtag.base05;
          BrightText = withHashtag.base08;
          PlaceholderText = withHashtag.base03;
          "WindowText-disabled" = withHashtag.base03;
          "Text-disabled" = withHashtag.base03;
          "ButtonText-disabled" = withHashtag.base03;
          "HighlightedText-disabled" = withHashtag.base03;
        };

        cover_grid_background = {
          migrated = true;
          dark = rgb "base00";
          light = rgb "base00";
          dark_texture = null;
          light_texture = null;
        };

        # [family point-size weight italic], as calibre's QFont(*font) expects.
        font = [
          fonts.sansSerif.name
          fonts.sizes.applications
          400
          false
        ];
      };

      # calibre reads user overrides of its resources from here.
      xdg.configFile."calibre/resources/templates/book_details.css".text = ''
        body, td { background-color: transparent; }
        body.horizontal table td.title { white-space: nowrap }
        a { text-decoration: none; color: ${withHashtag.base0D}; }
        .comments { margin-top: 0; padding-top: 0; text-indent: 0 }
        .comments h3, .comments-heading {
          font-size: larger;
          font-weight: bold;
          color: ${withHashtag.base0E};
        }
        table.fields { margin-bottom: 0; padding-bottom: 0; }
        table.fields td { vertical-align: top }
        table.fields td.title {
          font-weight: normal;
          font-style: italic;
          color: ${withHashtag.base03};
          text-align: right;
        }
        .series_name { font-style: italic; color: ${withHashtag.base0B}; }
      '';
    };
}
