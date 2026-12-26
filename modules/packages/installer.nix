{
  perSystem = { pkgs, ... }: {
    packages.install-tools = pkgs.callPackage ./_installer/package.nix { };
  };
}
