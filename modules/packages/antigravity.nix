{ ... }: {
  nixpkgs.allowedUnfree = [
    "antigravity"
  ];

  perSystem = { pkgs, ... }: {
    packages.antigravity = pkgs.callPackage ./_antigravity/package.nix { };
  };
}
