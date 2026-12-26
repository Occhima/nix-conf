{
  flake.modules.nixos.vm =
    {
      config,
      lib,
      ...
    }:
    let
      inherit (lib)
        mkOption
        types
        ;
      cfg = config.modules.virtualisation.vm;
      hasDiskoConfig = config ? disko;
      vmVariantAttr = if hasDiskoConfig then "vmVariantWithDisko" else "vmVariant";
    in
    {
      options.modules.virtualisation.vm = {
        memorySize = mkOption {
          type = types.int;
          default = 2048;
          description = "Memory size for the VM in MB";
        };
        diskSize = mkOption {
          type = types.int;
          default = 10240;
          description = "Disk size for the VM in MB";
        };
      };

      config = {
        services.qemuGuest.enable = true;
        services.spice-vdagentd.enable = true;

        boot.loader.systemd-boot.enable = true;
        boot.loader.efi.canTouchEfiVariables = true;

        virtualisation = {
          ${vmVariantAttr} = {
            virtualisation = {
              libvirtd.enable = true;
              spiceUSBRedirection.enable = true;
              memorySize = cfg.memorySize;
              diskSize = cfg.diskSize;
            };
          };
        };
        programs.virt-manager.enable = true;
      };
    };
}
