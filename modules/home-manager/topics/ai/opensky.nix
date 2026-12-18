{ config, ... }:
let
  flakePkgs = config.flake.packages;
in
{
  flake.modules.homeManager.opensky =
    { lib, pkgs, ... }:
    let
      inherit (lib) getExe;
      system = pkgs.stdenv.hostPlatform.system;
      opensky = flakePkgs.${system}.opensky;
    in
    {
      home.packages = [ opensky ];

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
