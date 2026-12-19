{
  flake.modules.homeManager.codegraph =
    { lib, self', ... }:
    let
      inherit (self'.packages) codegraph;
    in
    {
      home.packages = [ codegraph ];

      programs.mcp.servers.codegraph = {
        command = lib.getExe codegraph;
        args = [
          "serve"
          "--mcp"
        ];
        type = "stdio";
      };
    };
}
