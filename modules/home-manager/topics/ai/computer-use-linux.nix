{ config, ... }:
let
  flakePkgs = config.flake.packages;
in
{
  flake.modules.nixos.desktop-a11y = {
    services.gnome.at-spi2-core.enable = true;
  };

  flake.modules.homeManager.computer-use-linux =
    {
      config,
      lib,
      pkgs,
      ...
    }:
    let
      inherit (lib) getExe;
      computer-use-linux = flakePkgs.${pkgs.stdenv.hostPlatform.system}.computer-use-linux;
      bin = getExe computer-use-linux;
      plugin = "computer-use-linux@computer-use-linux";
      marketplace = "${computer-use-linux.src}";
    in
    {
      home.packages = [ computer-use-linux ];

      home.sessionVariables.COMPUTER_USE_LINUX_BIN = bin;
      systemd.user.sessionVariables.COMPUTER_USE_LINUX_BIN = bin;

      dconf.settings."org/gnome/desktop/interface".toolkit-accessibility = true;

      programs.claude-code.settings = {
        env.COMPUTER_USE_LINUX_BIN = bin;
        extraKnownMarketplaces.computer-use-linux.source = {
          source = "directory";
          path = marketplace;
        };
        enabledPlugins.${plugin} = true;
      };

      programs.codex.settings = {
        marketplaces.computer-use-linux = {
          source_type = "local";
          source = marketplace;
        };
        plugins.${plugin}.enabled = true;
      };

      home.activation.codexComputerUseLinux = lib.hm.dag.entryAfter [ "linkGeneration" ] ''
        CODEX_HOME=${config.home.sessionVariables.CODEX_HOME} \
          run ${getExe config.programs.codex.package} plugin add ${plugin} >/dev/null \
          || echo "codex plugin add ${plugin} failed" >&2
      '';
    };
}
