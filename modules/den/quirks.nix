{ config, lib, ... }:
{
  den.quirks.persist.description = "System paths kept across reboots on impermanent hosts";

  den.aspects.impermanence = {
    persist.directories = [ "/var/lib" ];
    nixos =
      { persist, ... }:
      {
        imports = [ config.flake.modules.nixos.impermanence ];
        modules.system.file-system.impermanence = lib.zipAttrsWithNames [
          "files"
          "directories"
        ] (_: lib.concatLists) persist;
      };
  };
}
