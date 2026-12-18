# opensky: flake output wiring; the package expression lives in
# ./_opensky/package.nix.
{
  perSystem = { pkgs, ... }: {
    packages.opensky = pkgs.callPackage ./_opensky/package.nix { };
  };
}
