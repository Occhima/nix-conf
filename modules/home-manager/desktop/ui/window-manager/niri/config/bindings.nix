{
  flake.modules.homeManager.niri =
    {
      lib,
      pkgs,
      ...
    }:
    let
      workspaceNumbers = lib.range 1 9;
      focusWorkspaces = lib.listToAttrs (
        map (number: {
          name = "Mod+${toString number}";
          value.focus-workspace = number;
        }) workspaceNumbers
      );
      moveToWorkspaces = lib.listToAttrs (
        map (number: {
          name = "Mod+Shift+${toString number}";
          value.move-window-to-workspace = {
            _args = [ number ];
            _props.focus = false;
          };
        }) workspaceNumbers
      );
    in
    {
      # This aspect owns compositor mechanics only. Applications add their
      # bindings from their own dendritic modules.
      wayland.windowManager.niri.settings.binds = {
        "Mod+K" = {
          _props.repeat = false;
          close-window = { };
        };
        "Mod+Shift+M" = {
          _props.repeat = false;
          quit._props.skip-confirmation = true;
        };
        "Mod+V".toggle-window-floating = { };
        "Mod+F".fullscreen-window = { };
        "Mod+O" = {
          _props.repeat = false;
          toggle-overview = { };
        };
        "Mod+Shift+Slash" = {
          _props.repeat = false;
          show-hotkey-overlay = { };
        };

        "Mod+Left".focus-column-left = { };
        "Mod+Right".focus-column-right = { };
        "Mod+Up".focus-window-up = { };
        "Mod+Down".focus-window-down = { };
        "Mod+Ctrl+Left".consume-or-expel-window-left = { };
        "Mod+Ctrl+Right".consume-or-expel-window-right = { };
        "Mod+Ctrl+Up".move-window-up = { };
        "Mod+Ctrl+Down".move-window-down = { };

        "Mod+Shift+Left".focus-monitor-left = { };
        "Mod+Shift+Right".focus-monitor-right = { };
        "Mod+Shift+Up".focus-monitor-up = { };
        "Mod+Shift+Down".focus-monitor-down = { };
        "Mod+Ctrl+Shift+Left".move-column-to-monitor-left = { };
        "Mod+Ctrl+Shift+Right".move-column-to-monitor-right = { };
        "Mod+Ctrl+Shift+Up".move-column-to-monitor-up = { };
        "Mod+Ctrl+Shift+Down".move-column-to-monitor-down = { };

        "Mod+BracketLeft".focus-workspace-up = { };
        "Mod+BracketRight".focus-workspace-down = { };
        "Mod+WheelScrollUp" = {
          _props.cooldown-ms = 150;
          focus-workspace-up = { };
        };
        "Mod+WheelScrollDown" = {
          _props.cooldown-ms = 150;
          focus-workspace-down = { };
        };
        "Mod+D".focus-monitor-next = { };
        "Mod+Shift+D".move-column-to-monitor-next = { };

        "Mod+T".toggle-column-tabbed-display = { };
        "Mod+Comma".consume-window-into-column = { };
        "Mod+Period".expel-window-from-column = { };
        "Mod+R".switch-preset-column-width = { };
        "Mod+Minus".set-column-width = "-10%";
        "Mod+Equal".set-column-width = "+10%";
        "Mod+Shift+Minus".set-window-height = "-10%";
        "Mod+Shift+Equal".set-window-height = "+10%";
        "Mod+C" = {
          _props = {
            repeat = false;
            hotkey-overlay-title = "Pick and copy a color";
          };
          spawn-sh = ''
            color="$(niri msg pick-color | sed -n 's/^Hex: //p')"
            [ -n "$color" ] && printf '%s' "$color" | wl-copy
          '';
        };
        "Mod+Ctrl+C".center-visible-columns = { };
        "Mod+M".maximize-column = { };
        "Mod+Home".focus-column-first = { };
        "Mod+End".focus-column-last = { };
        "Mod+Shift+V".switch-focus-between-floating-and-tiling = { };

        "XF86AudioRaiseVolume" = {
          _props.allow-when-locked = true;
          spawn-sh = "wpctl set-volume -l 1.0 @DEFAULT_AUDIO_SINK@ 5%+";
        };
        "XF86AudioLowerVolume" = {
          _props.allow-when-locked = true;
          spawn-sh = "wpctl set-volume @DEFAULT_AUDIO_SINK@ 5%-";
        };
        "XF86AudioMute" = {
          _props.allow-when-locked = true;
          spawn-sh = "wpctl set-mute @DEFAULT_AUDIO_SINK@ toggle";
        };
        "XF86AudioPlay" = {
          _props.allow-when-locked = true;
          spawn = [
            (lib.getExe pkgs.playerctl)
            "play-pause"
          ];
        };
        "XF86AudioNext" = {
          _props.allow-when-locked = true;
          spawn = [
            (lib.getExe pkgs.playerctl)
            "next"
          ];
        };
        "XF86AudioPrev" = {
          _props.allow-when-locked = true;
          spawn = [
            (lib.getExe pkgs.playerctl)
            "previous"
          ];
        };
      }
      // focusWorkspaces
      // moveToWorkspaces;
    };
}
