{
  flake.modules.nixos.media-sound-pipewire =
    {
      lib,
      pkgs,
      config,
      ...
    }:
    let
      inherit (lib)
        mkIf
        mkMerge
        mapAttrs
        mkOption
        types
        mkOptionDefault
        mkBefore
        singleton
        ;
      cfg = config.modules.hardware.media.sound;
      mapOptionDefault = mapAttrs (_: mkOptionDefault);
    in
    {
      options.modules.hardware.media.sound.optimizedSettings = mkOption {
        type = types.bool;
        default = false;
        description = "Enable optimized settings for the audio server";
      };

      config = mkMerge [
        {
          # Core pipewire configuration
          services.pipewire = {
            enable = true;
            audio.enable = true;
            pulse.enable = true;

            alsa = {
              enable = true;
              support32Bit = pkgs.stdenv.hostPlatform.isx86;
            };

            # Enable wireplumber
            wireplumber.enable = true;

            extraConfig.pipewire."60-echo-cancel"."context.modules" = singleton {
              name = "libpipewire-module-echo-cancel";
              args = {
                "library.name" = "aec/libspa-aec-webrtc";
                "aec.args"."webrtc.gain_control" = true;
                "source.props" = {
                  "node.name" = "echo-cancel-source";
                  "node.description" = "Echo-cancelled microphone";
                  "priority.session" = 0;
                };
                "sink.props" = {
                  "node.name" = "echo-cancel-sink";
                  "node.description" = "Echo-cancelled output";
                  "priority.session" = 0;
                };
              };
            };
          };

          # Make sure pipewire services start properly
          systemd.user.services = {
            pipewire.wantedBy = [ "default.target" ];
            pipewire-pulse.wantedBy = [ "default.target" ];
          };

          # Realtime kit for better audio performance
          security.rtkit.enable = true;

          # Essential audio utilities
          environment.systemPackages = with pkgs; [
            alsa-utils
            pavucontrol
            pulseaudio # For pactl
            pipewire.jack # pw-jack <app> for JACK clients
          ];
        }

        # Optimized PipeWire settings
        (mkIf cfg.optimizedSettings {
          services.pipewire.extraConfig = {
            pipewire = {
              # Logging settings
              "10-logging" = {
                "context.properties"."log.level" = 3;
              };

              # Default settings
              "10-defaults" = {
                "context.properties" = mapOptionDefault {
                  "clock.power-of-two-quantum" = true;
                  "core.daemon" = true;
                  "core.name" = "pipewire-0";
                  "link.max-buffers" = 16;
                  "settings.check-quantum" = true;
                };

                "context.spa-libs" = mapOptionDefault {
                  "audio.convert.*" = "audioconvert/libspa-audioconvert";
                  "avb.*" = "avb/libspa-avb";
                  "api.alsa.*" = "alsa/libspa-alsa";
                  "api.v4l2.*" = "v4l2/libspa-v4l2";
                  "api.libcamera.*" = "libcamera/libspa-libcamera";
                  "api.bluez5.*" = "bluez5/libspa-bluez5";
                  "api.vulkan.*" = "vulkan/libspa-vulkan";
                  "api.jack.*" = "jack/libspa-jack";
                  "support.*" = "support/libspa-support";
                  "video.convert.*" = "videoconvert/libspa-videoconvert";
                };
              };
            };

            pipewire-pulse = {
              "10-defaults" = {
                "context.spa-libs" = mapOptionDefault {
                  "audio.convert.*" = "audioconvert/libspa-audioconvert";
                  "support.*" = "support/libspa-support";
                };

                # "pulse.cmd" = mkBefore [
                #   {
                #     cmd = "load-module";
                #     args = "module-always-sink";
                #     flags = [ ];
                #   }
                # ];

                "pulse.rules" = mkBefore [
                  {
                    # Fix for apps that don't support S16 sample format
                    matches = [
                      { "application.process.binary" = "teams"; }
                      { "application.process.binary" = "teams-insiders"; }
                      { "application.process.binary" = "skypeforlinux"; }
                    ];
                    actions.quirks = [ "force-s16-info" ];
                  }
                  {
                    # Fix for Firefox capture streams
                    matches = singleton { "application.process.binary" = "firefox"; };
                    actions.quirks = [ "remove-capture-dont-move" ];
                  }
                ];
              };
            };
          };
        })
      ];
    };
}
