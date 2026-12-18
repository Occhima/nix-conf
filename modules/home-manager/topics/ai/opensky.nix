{ config, ... }:
let
  flakePkgs = config.flake.packages;
in
{
  flake.modules.nixos.desktop-a11y = {
    services.gnome.at-spi2-core.enable = true;
  };

  flake.modules.homeManager.opensky =
    {
      config,
      lib,
      pkgs,
      ...
    }:
    let
      inherit (lib) getExe;
      system = pkgs.stdenv.hostPlatform.system;
      opensky = flakePkgs.${system}.opensky;
      computer-use-linux = flakePkgs.${system}.computer-use-linux;
      plugin = "computer-use-linux@computer-use-linux";
      marketplace = "${computer-use-linux.src}";
    in
    {
      home.packages = [
        opensky
        computer-use-linux
      ];

      home.sessionVariables.COMPUTER_USE_LINUX_BIN = getExe computer-use-linux;
      systemd.user.sessionVariables.COMPUTER_USE_LINUX_BIN = getExe computer-use-linux;

      programs.claude-code.settings = {
        env.COMPUTER_USE_LINUX_BIN = getExe computer-use-linux;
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

      dconf.settings."org/gnome/desktop/interface".toolkit-accessibility = true;

      systemd.user.services.opensky = {
        Unit = {
          Description = "Opensky desktop agent";
          PartOf = [ "graphical-session.target" ];
          After = [ "graphical-session.target" ];
        };
        Service = {
          ExecStart = "${getExe opensky} --login";
          Restart = "on-failure";
          RestartSec = 5;
        };
        Install.WantedBy = [ "graphical-session.target" ];
      };
    };
}
