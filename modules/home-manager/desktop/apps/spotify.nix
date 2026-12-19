{ inputs, ... }: {
  flake-file.inputs.spicetify-nix = {
    url = "github:Gerg-L/spicetify-nix";
    inputs.nixpkgs.follows = "nixpkgs";
  };

  nixpkgs.allowedUnfree = [
    "spotify"
    "spicetify-text"
  ];

  flake.modules.homeManager.spotify =
    { inputs', ... }:
    let
      spicePkgs = inputs'.spicetify-nix.legacyPackages;
    in
    {
      imports = [ inputs.spicetify-nix.homeManagerModules.default ];

      config = {
        programs.spicetify = {
          enable = true;
          enabledCustomApps = builtins.attrValues { inherit (spicePkgs.apps) lyricsPlus ncsVisualizer; };
          enabledExtensions = builtins.attrValues {
            inherit (spicePkgs.extensions)
              adblockify
              hidePodcasts
              featureShuffle
              ;
          };
          experimentalFeatures = true;
          alwaysEnableDevTools = true;
          # TODO: Change to theme targets ...
        };
      };
    };
}
