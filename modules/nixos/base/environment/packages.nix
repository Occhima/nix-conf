{ config, ... }:
{
  flake.modules.nixos.environment.imports = [ config.flake.modules.nixos.environment-packages ];

  flake.modules.nixos.environment-packages = { self', ... }: {
    programs = {
      git.enable = true;
      vim.enable = true;
      zsh.enable = true;
    };

    environment.systemPackages = [ self'.packages.install-tools ];
  };
}
