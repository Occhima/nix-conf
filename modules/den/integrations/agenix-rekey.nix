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
        cachix-key.owner = config.modules.accounts.mainUser;
        maestral.owner = config.modules.accounts.mainUser;
        openrouter-api-key.owner = config.modules.accounts.mainUser;
      };
    };
  };
}
