{ inputs, ... }: {
  flake-file.inputs.zen-browser = {
    url = "github:0xc000022070/zen-browser-flake";
    inputs.nixpkgs.follows = "nixpkgs";
    inputs.home-manager.follows = "home-manager";
  };

  flake.modules.homeManager.browser-zen-beta =
    # NOTE: another feature stolen from the isabelroses/dotfiles repo
    { pkgs, ... }: {
      imports = [
        inputs.zen-browser.homeModules.beta
      ];

      config = {
        xdg.mimeApps = {
          enable = true;
          defaultApplications = {
            "text/html" = "zen-beta.desktop";
            "text/xml" = "zen-beta.desktop";
            "application/xhtml+xml" = "zen-beta.desktop";
            "application/x-xpinstall" = "zen-beta.desktop";
            "x-scheme-handler/http" = "zen-beta.desktop";
            "x-scheme-handler/https" = "zen-beta.desktop";
            "x-scheme-handler/about" = "zen-beta.desktop";
            "x-scheme-handler/unknown" = "zen-beta.desktop";
          };
        };

        programs.zen-browser = {
          enable = true;

          policies = {
            DisableAppUpdate = true;
            DisableFirefoxStudies = true;
            DisablePocket = true;
            DisableTelemetry = true;
            DontCheckDefaultBrowser = true;
            NoDefaultBookmarks = true;
            OfferToSaveLogins = false;
          };

          profiles.default = {
            # NOTE: the zen browser flake enables sine support
            id = 0;
            isDefault = true;
            extensions.packages = with pkgs.nur.repos.rycee.firefox-addons; [
              ublock-origin
              refined-github
              violentmonkey
              foxyproxy-standard
              sponsorblock
              vimium
              search-by-image
              single-file
              owasp-penetration-testing-kit
            ];

            search = {
              force = true;
              default = "ddg";
              engines = {
                mynixos = {
                  name = "My NixOS";
                  urls = [
                    {
                      template = "https://mynixos.com/search?q={searchTerms}";
                      params = [
                        {
                          name = "query";
                          value = "searchTerms";
                        }
                      ];
                    }
                  ];
                  icon = "${pkgs.nixos-icons}/share/icons/hicolor/scalable/apps/nix-snowflake.svg";
                  definedAliases = [ "@nx" ];
                };
                github = {
                  name = "GitHub Search";
                  urls = [
                    {
                      template = "https://github.com/search?q={searchTerms}";
                    }
                  ];
                  definedAliases = [ "@gh" ];
                };
              };
            };
          };
        };
      };
    };
}
