{
  flake.modules.homeManager.ai =
    { pkgs, lib, ... }:
    let
      port = 8765;

      src = pkgs.fetchFromGitHub {
        owner = "guillaumemeyer";
        repo = "watermarks-remover";
        rev = "v0.7.0";
        hash = "sha256-day6c49O/TxV4AK9GLn5hEO3+8p01IK10EEHKDbeLFo=";
      };

      skills = lib.genAttrs [ "remove-ai-marks" "clean-user-facing-text" ] (
        name: "${src}/skills/${name}"
      );
    in
    {
      systemd.user.services.watermarks-remover = {
        Unit.Description = "watermarks-remover provenance cleaning service";
        Service = {
          ExecStart = "${lib.getExe pkgs.python3} ${src}/service/scripts/server.py --host 127.0.0.1 --port ${toString port}";
          Environment = "PATH=${
            lib.makeBinPath [
              pkgs.ffmpeg-headless
              pkgs.exiftool
              pkgs.qpdf
              pkgs.ghostscript
            ]
          }";
          Restart = "on-failure";
        };
        Install.WantedBy = [ "default.target" ];
      };

      home.sessionVariables.WATERMARKS_SERVICE_URL = "http://127.0.0.1:${toString port}";

      programs.claude-code = {
        inherit skills;
        settings.hooks.PostToolUse = [
          {
            matcher = "Write|Edit|MultiEdit|NotebookEdit";
            hooks = [
              {
                type = "command";
                command = "${lib.getExe pkgs.python3} ${src}/service/scripts/hook_written_file.py --mode check";
                timeout = 30;
              }
            ];
          }
        ];
      };
      programs.opencode = { inherit skills; };
      programs.codex = { inherit skills; };
    };
}
