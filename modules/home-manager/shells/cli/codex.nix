{
  flake.modules.homeManager.codex =
    { config, pkgs, ... }:
    {
      programs.codex = {
        enable = true;
        package = pkgs.stdenvNoCC.mkDerivation rec {
          pname = "codex";
          version = "0.176.0-alpha.37";
          src = pkgs.fetchurl {
            url = "https://github.com/openai/codex/releases/download/rust-v${version}/codex-package-x86_64-unknown-linux-musl.tar.gz";
            hash = "sha256-TOQW2YcVdIjCrMDCXoHJUVGkW6wdZ3WNtPQ4+sBa3zM=";
          };
          sourceRoot = ".";
          dontFixup = true;
          installPhase = "mkdir $out && cp -r bin codex-package.json codex-path codex-resources $out";
          meta.mainProgram = "codex";
        };
        enableMcpIntegration = true;

        settings = {
          features.tui_dots = true;
          projects = {
            ${config.home.homeDirectory}.trust_level = "trusted";
            "${config.home.homeDirectory}/.config/flake".trust_level = "trusted";
          };
          model_provider = "openai";
          model_reasoning_effort = "high";
          model_reasoning_summary = "concise";

          approval_policy = "on-request";
          sandbox_mode = "workspace-write";
          sandbox_workspace_write = {
            network_access = true;
          };

          # No vscode/cursor/windsurf installed; this is an Emacs/terminal setup.
          file_opener = "none";
          hide_agent_reasoning = false;

          history.persistence = "save-all";

          tui = {
            vim_mode_default = true;
            notifications = true;
          };
        };

        # Alternate configs selected with `codex --profile <name>`.
        profiles = {
          # Unattended runs (scripts, CI-style loops): never prompt.
          auto = {
            approval_policy = "never";
            sandbox_mode = "workspace-write";
          };
          # Read-only exploration: no writes, no surprises.
          strict = {
            approval_policy = "on-request";
            sandbox_mode = "read-only";
          };
        };

        rules.safety = ''
          prefix_rule(
            pattern = ["rm", "-rf"],
            decision = "prompt",
            justification = "Confirm destructive recursive delete",
          )
          prefix_rule(
            pattern = ["git", "push", "--force"],
            decision = "prompt",
            justification = "Confirm force push",
          )
          prefix_rule(
            pattern = ["git", "reset", "--hard"],
            decision = "prompt",
            justification = "Confirm hard reset discards uncommitted work",
          )
        '';
      };
    };
}
