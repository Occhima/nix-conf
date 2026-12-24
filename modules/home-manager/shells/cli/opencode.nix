{
  flake.modules.homeManager.opencode =
    { lib, pkgs, ... }:
    let
      heydamirUnslop = pkgs.fetchFromGitHub {
        owner = "heydamir";
        repo = "unslop";
        rev = "7b01aa91a3f0074dadc00d6d4b3d098ab12dcbfd";
        hash = "sha256-onlF8w/G19yL3MmaMkrnzWuy9pwCxE+ydWaqx/1LbyE=";
      };
    in
    {
      config = {
        programs.opencode = {
          enable = true;
          # "unslop" is already taken by the mshumer skill in topics/ai/skills
          skills.unslop-ui = "${heydamirUnslop}/skills/unslop";
          tui = lib.mkForce { };
          enableMcpIntegration = true;

          settings = {
            autoupdate = false;
            share = "manual";
            plugin = [
              "oh-my-openagent@latest"
              "opencode-claude-auth@latest"
              "opencode-goal-plugin@latest"
              # "opencode-openai-codex-auth@latest"
              "@mohak34/opencode-notifier"
              "@tarquinen/opencode-dcp"
              "@dietrichgebert/ponytail"
              # "@simonwjackson/opencode-direnv"
              # "harness-memory/plugin"
            ];

            permission = {
              read = {
                "*" = "allow";
                "./.env" = "deny";
                "./.env.*" = "deny";
                "./secrets/**" = "deny";
                "./venv/**" = "deny";
                "./config/credentials.json" = "deny";
                "./build" = "deny";
              };
            };
          };
        };
      };
    };
}
