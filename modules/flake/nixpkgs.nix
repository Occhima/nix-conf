{ config, ... }:
{
  perSystem = { system, ... }: {
    _module.args.pkgs = config.flake.lib.custom.mkPkgs { inherit system; };
  };
}
