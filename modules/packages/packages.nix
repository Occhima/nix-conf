{ lib, ... }:
let
  names = [
    "codegraph"
    "computer-use-linux"
    "docs"
    "feynman"
    "jcode"
    "opensky"
    "update-packages"
  ];
in
{
  perSystem = { pkgs, ... }: {
    packages = lib.genAttrs names (name: pkgs.callPackage ./_${name}/package.nix { });
  };
}
