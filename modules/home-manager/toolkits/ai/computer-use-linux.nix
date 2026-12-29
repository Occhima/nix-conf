{
  flake.modules.nixos.desktop-a11y = {
    services.gnome.at-spi2-core.enable = true;
  };

  flake.modules.homeManager.computer-use-linux =
    {
      lib,
      self',
      ...
    }:
    let
      inherit (lib) getExe;
      inherit (self'.packages) computer-use-linux;
      bin = getExe computer-use-linux;
      plugin = "computer-use-linux@computer-use-linux";
      marketplace = "${computer-use-linux.src}";
      skill = "${marketplace}/skills/computer-use-linux";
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

      programs.codex.plugins = [ "${marketplace}/plugins/computer-use-linux" ];

      programs.opencode = {
        skills.computer-use-linux = skill;
        settings.mcp.computer-use-linux = {
          type = "local";
          command = [
            bin
            "mcp"
          ];
        };
      };

      programs.jcode.mcpServers.computer-use-linux = {
        command = bin;
        args = [ "mcp" ];
        shared = false;
      };

      home.file = {
        ".jcode/skills/computer-use-linux".source = skill;
        ".pi/agent/skills/computer-use-linux".source = skill;
        ".pi/agent/extensions/computer-use-linux".source = marketplace;
      };
    };
}
