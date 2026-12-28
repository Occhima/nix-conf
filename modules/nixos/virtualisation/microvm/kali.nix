{ config, inputs, ... }:
{
  perSystem =
    { lib, system, ... }:
    {
      packages = lib.optionalAttrs (system == "x86_64-linux") {
        kali-vm = config.flake.nixosConfigurations.kali.config.microvm.declaredRunner;
      };
    };

  flake.modules.nixos.kali-vm =
    { pkgs, ... }:
    let
      kali = pkgs.writeShellApplication {
        name = "kali";
        runtimeInputs = [ pkgs.distrobox ];
        text = ''
          if ! sudo podman container exists kali; then
            distrobox create --root --yes --name kali \
              --image docker.io/kalilinux/kali-rolling \
              --volume /shared:/shared \
              --additional-packages "kali-linux-default openvpn seclists"
          fi
          exec distrobox enter --root kali "$@"
        '';
      };
    in
    {
      imports = [ inputs.microvm.nixosModules.microvm ];

      microvm = {
        hypervisor = "qemu";
        vcpu = 6;
        mem = 8192;
        graphics.enable = true;

        preStart = ''
          mkdir -p "$HOME/pentesting/vm/shared"
          cd "$HOME/pentesting/vm"
        '';
        volumes = [
          {
            image = "var.img";
            mountPoint = "/var";
            size = 80 * 1024;
          }
        ];
        shares = [
          {
            proto = "9p";
            tag = "ro-store";
            source = "/nix/store";
            mountPoint = "/nix/.ro-store";
            readOnly = true;
          }
          {
            proto = "9p";
            tag = "shared";
            source = "shared";
            mountPoint = "/shared";
          }
        ];
        interfaces = [
          {
            type = "user";
            id = "user";
            mac = "02:00:00:00:00:01";
          }
        ];
      };

      boot.kernelModules = [ "tun" ];

      networking.firewall.enable = false;

      users.users.kali = {
        isNormalUser = true;
        home = "/var/home/kali";
        initialPassword = "kali";
        extraGroups = [ "wheel" ];
      };
      security.sudo.wheelNeedsPassword = false;

      services = {
        xserver = {
          enable = true;
          desktopManager.xfce.enable = true;
        };
        displayManager.autoLogin = {
          enable = true;
          user = "kali";
        };
      };

      virtualisation.podman.enable = true;

      environment = {
        systemPackages = [
          kali
          pkgs.distrobox
          pkgs.firefox
        ];
        etc."xdg/autostart/kali.desktop".text = ''
          [Desktop Entry]
          Type=Application
          Name=Kali
          Exec=xfce4-terminal --hold --command=kali
        '';
      };
    };
}
