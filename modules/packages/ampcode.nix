{ ... }: {
  nixpkgs.allowedUnfree = [
    "ampcode"
  ];

  perSystem = { pkgs, ... }: {
    packages.ampcode = pkgs.callPackage ./_ampcode/package.nix { };
  };
}
