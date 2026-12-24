{
  flake.modules.nixos.yubikey =
    {
      lib,
      pkgs,
      ...
    }:
    let
      inherit (lib.modules) mkDefault;
    in
    {
      hardware.gpgSmartcards.enable = true;
      services = {
        pcscd.enable = true;
        yubikey-agent.enable = true;

        udev.packages = with pkgs; [
          yubikey-personalization
        ];
      };
      programs = mkDefault {
        ssh.startAgent = false;

        gnupg.agent = {
          enable = true;
          enableSSHSupport = true;
        };
      };

      # A touch replaces the sudo password. Without a key or a mapping, sudo
      # still asks for the password.
      security.pam = {
        services.sudo.u2f.enable = true;
        u2f.settings = {
          authfile = "/persist/etc/u2f-mappings";
          origin = "pam://occhima";
          appid = "pam://occhima";
          cue = true;
        };
      };

      environment.systemPackages = with pkgs; [
        yubikey-manager
        # yubikey-personalization-gui
        age
        age-plugin-yubikey
        age-plugin-fido2-hmac
        yubico-piv-tool
        pam_u2f
      ];
    };
}
