{
  flake.modules.nixos.media-sound-pulseaudio = { pkgs, ... }: {
    hardware.pulseaudio = {
      enable = true;
      support32Bit = pkgs.stdenv.hostPlatform.isx86;
      package = pkgs.pulseaudioFull;
    };

    environment.systemPackages = with pkgs; [
      alsa-utils
      pavucontrol
    ];
  };
}
