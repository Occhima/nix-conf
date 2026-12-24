{
  flake.modules.homeManager.ssh =
    {
      lib,
      osConfig ? { },
      ...
    }:
    let
      secrets = osConfig.age.secrets or { };
    in
    {
      config = {
        programs.ssh = {
          enable = true;
          enableDefaultConfig = false;
          settings."*" = {
            HashKnownHosts = true;
            Compression = true;
            IdentityFile = lib.mkIf (secrets ? ssh-occhima) [
              secrets.ssh-occhima.path
              "~/.ssh/id_ed25519"
            ];
          };

          # TODO...
          # settings."github.com" = mkIf hasAgeKeys {
          #   User = "git";
          #   HostName = "github.com";
          #   IdentityFile = osConfig.age.secrets.github.path;
          # };
        };
      };
    };
}
