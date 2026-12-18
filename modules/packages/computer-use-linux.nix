# computer-use-linux: flake output wiring; the package expression lives in
# ./_computer-use-linux/package.nix.
{
  perSystem = { pkgs, ... }: {
    packages.computer-use-linux = pkgs.callPackage ./_computer-use-linux/package.nix { };
  };
}
