{
  perSystem = { pkgs, ... }: {
    packages.jcode = pkgs.callPackage ./_jcode/package.nix { };
  };
}
