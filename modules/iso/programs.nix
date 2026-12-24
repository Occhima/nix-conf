{ config, ... }:
{
  flake.modules.nixos.iso.imports = [ config.flake.modules.nixos.iso-programs ];

  flake.modules.nixos.iso-programs =
    { pkgs, self', ... }:
    {
      system = {
        disableInstallerTools = true;

        tools = {
          nixos-enter.enable = true;
          nixos-install.enable = true;
          nixos-generate-config.enable = true;
        };
      };

      programs.git.package = pkgs.gitMinimal;
      services.pcscd.enable = true;
      environment.systemPackages = builtins.attrValues {
        inherit (pkgs)
          vim
          pciutils
          age
          age-plugin-yubikey
          age-plugin-fido2-hmac
          disko
          nix-output-monitor
          ;
        inherit (self'.packages) install-tools;
      };

      hardware.enableRedistributableFirmware = true;
    };
}
