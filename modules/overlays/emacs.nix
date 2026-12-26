{ inputs, ... }: {
  flake-file.inputs.emacs-overlay = {
    url = "github:nix-community/emacs-overlay";
    inputs.nixpkgs.follows = "nixpkgs";
  };

  flake.overlays.emacs-overlay = inputs.emacs-overlay.overlays.default;
  nixpkgs.internalOverlays = [ inputs.emacs-overlay.overlays.default ];
}
