{ config, ... }:
let
  inherit (config.flake.lib.custom) isWayland;
in
{
  nixpkgs.allowedUnfree = [
    "steam"
    "steam-unwrapped"
    "steam-run"
  ];

  flake.modules.nixos.steam =
    {
      config,
      lib,
      pkgs,
      ...
    }:
    let
      inherit (lib.modules) mkIf;
    in
    {
      options.modules.services.steam = {
      };

      config = {
        hardware.steam-hardware.enable = true;
        programs.steam = {
          enable = true;
          gamescopeSession.enable = true;
          protontricks.enable = true;
          extest.enable = true;
          package = mkIf (isWayland config) (
            pkgs.steam.override {
              extraEnv = {
                PROTON_ENABLE_WAYLAND = 1;
                PROTON_ENABLE_HDR = 1;
                ENABLE_HDR_WSI = 1;
                PROTON_NO_WM_DECORATION = 1;
                WAYLANDDRV_PRIMARY_MONITOR = config.modules.hardware.monitors.primaryMonitorName;

                PROTON_ENABLE_NVAPI = 1;
                PROTON_HIDE_NVIDIA_GPU = 0;
                PROTON_NVIDIA_LIBS_NO_32BIT = 1;
                PROTON_DLSS_UPGRADE = 1;
                PROTON_NVIDIA_NVOPTIX = 1;

                PROTON_USE_NTSYNC = 1;
                GAMEMODERUN = 1;

                DXVK_ASYNC = 1;
                DXVK_STATE_CACHE = 1;
                __GL_SHADER_DISK_CACHE = 1;
                __GL_SHADER_DISK_CACHE_SKIP_CLEANUP = 1;

                VKD3D_CONFIG = "dxr";
              };
            }
          );
        };
      };
    };
}
