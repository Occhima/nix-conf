{
  config,
  lib,
  self,
  ...
}:
let
  layout.devices.disk.system = {
    type = "disk";
    # disko-install supplies the actual disk with --disk system. The installed
    # system finds both filesystems by their GPT partition labels.
    device = "/dev/disk/by-id/MOTHERBOARD-UNSET";
    content = {
      type = "gpt";
      partitions = {
        ESP = {
          type = "EF00";
          label = "motherboard-esp";
          size = "1G";
          content = {
            type = "filesystem";
            format = "vfat";
            mountpoint = "/boot";
            mountOptions = [ "umask=0077" ];
          };
        };

        root = {
          label = "motherboard-root";
          size = "100%";
          content = {
            type = "filesystem";
            format = "ext4";
            mountpoint = "/";
          };
        };
      };
    };
  };
in
{
  flake.diskoConfigurations.motherboard = layout;

  perSystem =
    {
      inputs',
      pkgs,
      system,
      ...
    }:
    let
      host = self.nixosConfigurations.motherboard.config;
    in
    lib.optionalAttrs (system == "x86_64-linux") {
      packages.install-motherboard = pkgs.writeShellApplication {
        name = "install-motherboard";
        runtimeInputs = [
          inputs'.disko.packages.disko-install
          pkgs.coreutils
          pkgs.mkpasswd
          pkgs.util-linux
        ];
        runtimeEnv = {
          TARGET_FLAKE = "${self}#motherboard";
          PASSWORD_FILE = host.users.users.occhima.hashedPasswordFile;
          SUBSTITUTERS = toString host.nix.settings.substituters;
          TRUSTED_KEYS = toString host.nix.settings.trusted-public-keys;
        };
        text = builtins.readFile ./install-motherboard.sh;
      };
    };

  flake.modules.nixos.disko-motherboard = {
    imports = [ config.flake.modules.nixos.disko-base ];
    disko.devices = layout.devices;
  };
}
