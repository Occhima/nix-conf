{ den, nixos, ... }:
{
  den.aspects.motherboard = {
    includes = [
      den.aspects.system-base
      den.aspects.sshd
    ]
    ++ (map nixos [
      "headless"
      "network"
      "firewall"
      "boot-systemd"
      "disko-motherboard"
      "gpu-nvidia-compute"
      "ollama-cuda"
    ]);

    nixos =
      { config, lib, ... }:
      let
        inherit (config.services) ollama;
      in
      {
        boot.loader.efi.canTouchEfiVariables = true;
        boot.initrd.availableKernelModules = [
          "nvme"
          "vmd"
          "ahci"
          "xhci_pci"
          "usbhid"
          "usb_storage"
          "sd_mod"
        ];
        hardware.enableRedistributableFirmware = true;
        networking.useNetworkd = true;

        users.mutableUsers = false;
        users.users.root.hashedPassword = "!";
        security.sudo.wheelNeedsPassword = true;

        services.openssh.settings = {
          AllowUsers = [ "occhima" ];
          AllowAgentForwarding = false;
          AllowTcpForwarding = "local";
          AllowStreamLocalForwarding = "no";
          PermitOpen = "${ollama.host}:${toString ollama.port}";
          GatewayPorts = lib.mkForce "no";
        };
      };
  };
}
