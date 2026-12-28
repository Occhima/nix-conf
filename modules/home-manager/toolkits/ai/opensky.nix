{
  flake.modules.homeManager.opensky =
    { lib, self', ... }:
    let
      inherit (lib) getExe;
      inherit (self'.packages) opensky;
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
