{ config, ... }:
{
  flake.modules.nixos.environment.imports = [ config.flake.modules.nixos.environment-locale ];

  flake.modules.nixos.environment-locale = { lib, ... }: {
    time = {
      timeZone = "America/Sao_Paulo";
      hardwareClockInLocalTime = true;
    };

    i18n = {
      defaultLocale = "en_US.UTF-8";
      supportedLocales = lib.modules.mkDefault [
        "en_US.UTF-8/UTF-8"
      ];
    };
  };
}
