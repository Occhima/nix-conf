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
            IdentityFile = lib.mkIf (secrets ? ssh-occhima) secrets.ssh-occhima.path;
          };

          settings."github.com" = lib.mkIf (secrets ? ssh-git) {
            User = "git";
            IdentityFile = secrets.ssh-git.path;
            IdentitiesOnly = true;
          };
        };
      };
    };
}
