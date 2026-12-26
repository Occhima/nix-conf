{
  perSystem = { pkgs, ... }: {
    packages = {
      inherit (pkgs.callPackage ./_scripts/package.nix { })
        run-vm
        scripts
        ;
    };
  };
}
