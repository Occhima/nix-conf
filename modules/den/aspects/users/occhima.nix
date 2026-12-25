{
  config,
  den,
  hm,
  ...
}:
let
  inherit (config.flake.lib.custom) ifTheyExist;
  authorizedKeys = {
    keys = [
      "ssh-ed25519 AAAAC3NzaC1lZDI1NTE5AAAAIM/N9m28W8c9Fs9InErjlNRXCwPe1CR9HafzqjTcSis9"
    ];
    keyFiles = [ ../../../nixos/secrets/vault/ssh-occhima.pub ];
  };
in
{
  den.aspects.occhima-server = {
    includes = [ den.batteries.define-user ];
    user = {
      openssh = { inherit authorizedKeys; };
      extraGroups = [ "wheel" ];
      hashedPasswordFile = "/var/lib/nixos/occhima.hash";
    };
  };

  den.aspects.occhima = {
    user =
      { osConfig, ... }:
      {
        hashedPasswordFile =
          osConfig.age.secrets.login-beyond.path or (
            if osConfig.wsl.enable or false then
              "/var/lib/nixos/occhima.hash"
            else
              "/persist/var/lib/nixos/occhima.hash"
          );
        linger = true;

        openssh = { inherit authorizedKeys; };
        extraGroups = ifTheyExist osConfig [
          "systemd-journal"
          "audio"
          "video"
          "input"
          "nix"
          "docker"
          "libvirtd"
          "kvm"
        ];
      };

    provides.to-hosts.nixos =
      {
        config,
        lib,
        pkgs,
        ...
      }:
      let
        file = lib.escapeShellArg config.users.users.occhima.hashedPasswordFile;
        managed = config ? age.secrets.login-beyond;
        checkHash = ''
          if [[ ! -f ${file} ]] || ! ${pkgs.gawk}/bin/awk '
            /^[$]y[$][.\/0-9A-Za-z]+[$][.\/0-9A-Za-z]+[$][.\/0-9A-Za-z]{43}$/ { valid = 1 }
            END { exit !(NR == 1 && valid) }
          ' ${file}; then
            echo "Missing or invalid login hash at ${file}. Refusing to update accounts." >&2
            exit 1
          fi
        '';
      in
      {
        modules.accounts.mainUser = lib.mkDefault "occhima";

        system.activationScripts = lib.mkIf managed { agenixInstall.text = lib.mkAfter checkHash; };
        system.preSwitchChecks.occhima-password = lib.mkIf (!managed) ''
          if [[ -L ${file} || $(${pkgs.coreutils}/bin/stat -c '%u:%a' ${file}) != 0:600 ]]; then
            echo "Check ${file}. For first use, run FLAKE=. just prepare-password ${config.networking.hostName}." >&2
            exit 1
          fi
          ${checkHash}
        '';
      };

    includes = with den.aspects; [
      den.batteries.define-user
      den.batteries.primary-user
      (den.batteries.user-shell "zsh")
      (hm "home")
      (hm "neovim")
      (hm "espanso")
      (hm "web")
      (hm "data")
      (hm "dev")
      (hm "science")
      (hm "finance")
      shell
      personal-data
      emacs
      languages
      ai
      podman
      (den.lib.policy.when
        (
          {
            host ? null,
            ...
          }:
          host == null || host.hasAspect den.aspects.graphical
        )
        {
          includes = [ den.aspects.desktop ];
          homeManager.modules.desktop.apps.flatpak.packages = [
            "com.github.tchx84.Flatseal"
            # "com.github.flxzt.rnote"
          ];
        }
      )
    ];
  };
}
