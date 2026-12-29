{ config, ... }:
let
  inherit (config.flake.lib.guernica) assets;
in
{
  flake.modules.homeManager.themes-guernica-zen =
    { config, ... }:
    let
      colors = config.lib.stylix.colors.withHashtag;
      fonts = config.stylix.fonts;
    in
    {
      xdg.configFile."zen/default/chrome/zen-themes.css" = {
        text = "";
        force = true;
      };

      programs.zen-browser.profiles.default = {
        keyboardShortcuts = [
          {
            id = "zen-compact-mode-toggle";
            # Ctrl+Alt+C: swallowed by US-International keymap (Ctrl+Alt = AltGr).
            # Ctrl+Shift+M: collides with Firefox Responsive Design Mode.
            # Alt+Shift+M: clean — no AltGr, no Firefox built-in.
            key = "m";
            modifiers = {
              alt = true;
              shift = true;
            };
          }
        ];
        settings = {
          "zen.themes.disable-all" = true;

          "zen.widget.linux.transparency" = false;
          "browser.tabs.allow_transparent_browser" = false;

          "zen.view.window.scheme" = 0;
          "zen.theme.content-element-separation" = 0;
          "zen.view.grey-out-inactive-windows" = false;
          "zen.view.compact.enable-at-startup" = true;
          "zen.view.sidebar-expanded" = true;
          "zen.view.use-single-toolbar" = false;
          "zen.view.compact.sidebar-keep-hover.duration" = 400;
          "zen.urlbar.behavior" = "float";
          "zen.workspaces.continue-where-left-off" = true;
          "zen.welcome-screen.seen" = true;
          "browser.urlbar.suggest.topsites" = false;

          "font.default.x-western" = "sans-serif";
          "font.name.sans-serif.x-western" = fonts.sansSerif.name;
          "font.name.serif.x-western" = fonts.serif.name;
          "font.name.monospace.x-western" = fonts.monospace.name;
          "font.size.variable.x-western" = 15;
          "font.size.monospace.x-western" = 13;
        };

        userChrome = ''
          :root {
            --ink: ${colors.base00};
            --ash: ${colors.base01};
            --mid: ${colors.base02};
            --dim: ${colors.base03};
            --paper: ${colors.base05};
            --warn: ${colors.base0E};
            --live: ${colors.base0D};
            --mural: url("file://${assets.wallpaper}");
            --sans: "${fonts.sansSerif.name}";
            --mono: "${fonts.monospace.name}";
          }

          ${builtins.readFile ./zen.css}
        '';
      };
    };
}
