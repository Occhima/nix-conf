{ nixos, ... }:
{
  den.aspects.beyond = {
    includes = [ (nixos "agenix") ];
    nixos = { config, ... }: {
      age.rekey.hostPubkey = ../aspects/hosts/beyond/host.pub;
      age.secrets = {
        login-beyond = {
          owner = "root";
          mode = "0400";
          rekeyFile = ../aspects/hosts/beyond/login.age;
          generator.script = { pkgs, ... }: ''
            [[ -t 0 ]] || { echo "An interactive terminal is required." >&2; exit 1; }
            IFS= read -rsp "New Beyond password: " first || exit 1
            IFS= read -rsp " Repeat: " second || exit 1
            echo >&2
            [[ -n $first && $first == "$second" ]] || { echo "Empty or mismatched passwords." >&2; exit 1; }
            printf '%s\n' "$first" | ${pkgs.mkpasswd}/bin/mkpasswd --stdin --method=yescrypt
          '';
        };
        openrouter-api-key.owner = config.modules.accounts.mainUser;
        ssh-occhima = {
          owner = config.modules.accounts.mainUser;
          rekeyFile = ../../nixos/secrets/vault/ssh-occhima.age;
          generator.script =
            {
              pkgs,
              lib,
              file,
              ...
            }:
            ''
              key=$(exec 3>&1; ${pkgs.openssh}/bin/ssh-keygen -q -t mldsa44-ed25519 -N "" -C occhima -f /proc/self/fd/3 <<<y >/dev/null 2>&1; true)
              ${pkgs.openssh}/bin/ssh-keygen -y -f /dev/stdin <<<"$key" > ${
                lib.escapeShellArg (lib.removeSuffix ".age" file + ".pub")
              }
              printf '%s\n' "$key"
            '';
        };
      };
    };
  };
}
