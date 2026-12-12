{ config, lib, ... }:
let
  hm = config.flake.modules.homeManager;
  inherit (config.flake.lib.custom) hyprlandLib;

  configName = "guernica-ukishima";

  surfaceBindings = [
    {
      key = "Space";
      ctrl = false;
      page = "launcher";
      title = "Search applications";
    }
    {
      key = "X";
      ctrl = false;
      page = "clipboard";
      title = "Search clipboard history";
    }
    {
      key = "B";
      page = "bluetooth";
      title = "Open Bluetooth devices";
    }
    {
      key = "M";
      page = "mixer";
      title = "Open display and audio mixer";
    }
    {
      key = "S";
      page = "system";
      title = "Open system performance";
    }
    {
      key = "A";
      page = "calendar";
      title = "Open weather and calendar";
    }
    {
      key = "U";
      page = "media";
      title = "Open media controls";
    }
    {
      key = "N";
      page = "notifications";
      title = "Open notifications";
    }
    {
      key = "I";
      page = "network";
      title = "Open network controls";
    }
    {
      key = "P";
      page = "power";
      title = "Open power menu";
    }
    {
      key = "I";
      ctrl = false;
      page = "ai";
      title = "Open AI chat";
    }
    {
      key = "I";
      ctrl = false;
      shift = true;
      page = "voice";
      title = "Talk to AI";
    }
    {
      key = "I";
      ctrl = false;
      alt = true;
      page = "voice-mute";
      title = "Mute AI voice";
    }
    {
      key = "O";
      ctrl = false;
      alt = true;
      page = "voice-off";
      title = "End AI voice";
    }
    {
      key = "Escape";
      page = "hide";
      title = "Close Guernica surfaces";
    }
  ];

  modifiersOf =
    binding:
    lib.optional (binding.ctrl or true) "CTRL"
    ++ lib.optional (binding.shift or false) "SHIFT"
    ++ lib.optional (binding.alt or false) "ALT";

  ipcArgs = hmConfig: page: [
    "${hmConfig.programs.quickshell.package}/bin/qs"
    "-c"
    configName
    "ipc"
    "call"
    "guernica-island"
    "toggle"
    page
  ];
in
{
  flake.modules.homeManager.themes-guernica-quickshell-ukishima =
    { config, pkgs, ... }:
    let
      ipcCommand = page: lib.escapeShellArgs (ipcArgs config page);

      cliphistWatcher = type: {
        name = "guernica-cliphist-${type}";
        value = {
          Unit = {
            Description = "Guernica ${type} clipboard history";
            PartOf = [ "graphical-session.target" ];
            After = [ "graphical-session.target" ];
          };
          Service = {
            ExecStart = "${pkgs.wl-clipboard}/bin/wl-paste --type ${type} --watch ${lib.getExe pkgs.cliphist} store";
            Restart = "on-failure";
            RestartSec = 1;
          };
          Install.WantedBy = [ "graphical-session.target" ];
        };
      };

      qs-ai-voice = pkgs.writeShellApplication {
        name = "qs-ai-voice";
        runtimeInputs = [
          config.programs.codex.package
          pkgs.pipewire
        ];
        text = ''
          export CODEX_HOME=${config.home.sessionVariables.CODEX_HOME}
          exec ${pkgs.python3.withPackages (p: [ p.aiortc ])}/bin/python3 -I ${./qs-ai-voice.py}
        '';
      };
    in
    {
      imports = [ hm.themes-guernica-quickshell-common ];

      programs.quickshell = {
        activeConfig = configName;
        configs.${configName} = config.lib.guernicaQuickshell.themedConfig "ukishima" [ ];
      };

      home.packages = with pkgs; [
        brightnessctl
        cliphist
        qs-ai-voice
        material-symbols
        wl-clipboard
      ];

      systemd.user.services = lib.listToAttrs (
        map cliphistWatcher [
          "text"
          "image"
        ]
      );

      wayland.windowManager.hyprland.settings =
        hyprlandLib.mkBinds config.wayland.windowManager.hyprland.configType
          (
            map (binding: {
              modifiers = [ "SUPER" ] ++ modifiersOf binding;
              key = lib.toUpper binding.key;
              dispatcher = "exec";
              argument = ipcCommand binding.page;
              lua = hyprlandLib.luaExec (ipcCommand binding.page);
            }) surfaceBindings
          );

      assertions =
        let
          active = config.programs.quickshell.activeConfig;
          commands = map hyprlandLib.bindCommand (config.wayland.windowManager.hyprland.settings.bind or [ ]);
          islandBinds = lib.filter (lib.hasInfix "guernica-island") commands;
        in
        [
          {
            assertion = config.programs.quickshell.configs ? ${active};
            message = "quickshell activeConfig ${active} has no matching entry in programs.quickshell.configs";
          }
          {
            assertion = islandBinds != [ ] && lib.all (lib.hasInfix active) islandBinds;
            message = "island keybinds must drive the active quickshell config (${active})";
          }
        ];
    };

  flake.modules.homeManager.niri =
    { config, ... }:
    {
      programs.niri.settings.binds = lib.listToAttrs (
        map (binding: {
          name =
            lib.concatMapStrings (modifier: "${lib.toSentenceCase modifier}+") (
              [ "MOD" ] ++ modifiersOf binding
            )
            + binding.key;
          value = {
            repeat = false;
            hotkey-overlay.title = binding.title;
            action.spawn = ipcArgs config binding.page;
          };
        }) surfaceBindings
      );
    };
}
