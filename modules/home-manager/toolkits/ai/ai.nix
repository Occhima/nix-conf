{ config, ... }:
let
  agentsMd = config.flake.lib.custom.aiAssets.agentsMd;
  skills = builtins.mapAttrs (name: _: ./skills + "/${name}") (builtins.readDir ./skills);
in
{
  flake.lib.custom.aiAssets = {
    skills = ./skills;
    agentsMd = ./AGENTS.md;
  };

  flake.modules.homeManager.ai =
    # NOTE: Stolen from: https://github.com/s3igo/dotfiles/blob/82929b20af8f66acfbbc41a614fbfbb9de1385e6/home/aider.nix#L4
    # MCP servers config stolen from: https://github.com/ViZiD/dotfiles/blob/master/modules/cli/vibecoding.nix
    {
      pkgs,
      lib,
      config,
      osConfig ? { },
      ...
    }:
    let
      inherit (lib) mkIf getExe getExe';
      hasAgeKeys = (osConfig.age.secrets or { }) ? openrouter-api-key;

      graphify = pkgs.graphify.overridePythonAttrs (old: {
        dependencies = old.dependencies ++ old.optional-dependencies.mcp;
        postPatch = (old.postPatch or "") + ''
          substituteInPlace graphify/detect.py \
            --replace-fail "DOC_EXTENSIONS = {" "DOC_EXTENSIONS = {'.nix', '.qml', "
        '';
      });
      mcp-nixos = pkgs.mcp-nixos.override {
        python3Packages = pkgs.python3Packages.overrideScope (
          _: prev: {
            fastmcp = prev.fastmcp.overridePythonAttrs { doCheck = false; };
          }
        );
      };
      graphifyOpencodePlugin = pkgs.runCommand "graphify-opencode-plugin.js" { } ''
        export HOME=$TMPDIR GRAPHIFY_NO_AUTO_REFRESH=1
        cd $TMPDIR
        ${graphify}/bin/graphify opencode install >&2
        cp .opencode/plugins/graphify.js $out
      '';
      graphifyGuard = mode: {
        type = "command";
        command = "${graphify}/bin/graphify hook-guard ${mode}";
      };
      rtkHook = harness: {
        matcher = "Bash";
        hooks = [
          {
            type = "command";
            command = "${getExe pkgs.rtk} hook ${harness}";
          }
        ];
      };
      rtkPlugins = pkgs.runCommand "rtk-plugins" { } ''
        export HOME=$TMPDIR
        ${getExe pkgs.rtk} init -g --opencode --no-patch
        ${getExe pkgs.rtk} init -g --agent pi
        install -D .config/opencode/plugins/rtk.ts $out/opencode.ts
        install -D .pi/agent/extensions/rtk.ts $out/pi.ts
      '';
      rtkTransform = pkgs.writeShellApplication {
        name = "jcode-rtk";
        runtimeInputs = [
          pkgs.rtk
          pkgs.jq
        ];
        text = ''
          [ "$JCODE_HOOK_TOOL_NAME" = bash ] || exit 0
          input=$(cat)
          cmd=$(jq -r '.command // empty' <<<"$input")
          new=$(rtk rewrite "$cmd" 2>/dev/null) || true
          [ -n "$new" ] || exit 0
          jq -c --arg c "$new" '.command = $c' <<<"$input"
        '';
      };
      engram = pkgs.buildGoModule rec {
        pname = "engram";
        version = "1.19.0";

        src = pkgs.fetchFromGitHub {
          owner = "Gentleman-Programming";
          repo = "engram";
          rev = "v${version}";
          hash = "sha256-EGcxj3GVLP5080oqaNFtK1FFv5gSDDyWXX7H1Pzf5Qs=";
        };

        vendorHash = "sha256-O+pC4x4DKNUWr7Sx9iZOjK6a64wrQA4/lnjvkNLBX64=";

        subPackages = [ "cmd/engram" ];

        env.CGO_ENABLED = 0;
        ldflags = [
          "-s"
          "-w"
          "-X main.version=${version}"
        ];

        doCheck = false;

        meta = {
          description = "Persistent memory for AI coding agents via MCP";
          homepage = "https://github.com/Gentleman-Programming/engram";
          license = pkgs.lib.licenses.mit;
          mainProgram = "engram";
        };
      };
    in
    {
      config = {
        home = {
          # TODO: add codeburn
          packages = [
            engram
            graphify
            pkgs.ripwire
            pkgs.rtk
          ];
        };

        services.ollama.enable = false;

        programs.claude-code = {
          agentsDir = ./agents;
          inherit skills;
          context = agentsMd;
          settings.hooks.PreToolUse = [
            {
              matcher = "Bash|Grep";
              hooks = [ (graphifyGuard "search") ];
            }
            {
              matcher = "Read|Glob";
              hooks = [ (graphifyGuard "read") ];
            }
            (rtkHook "claude")
          ];
        };
        programs.opencode = {
          settings.providers = mkIf hasAgeKeys {
            openrouter.settings.apiKey = "{file:${osConfig.age.secrets.openrouter-api-key.path}}";
          };
          agents = ./agents;
          inherit skills;
          context = agentsMd;
        };
        xdg.configFile."opencode/plugins/graphify.js".source = graphifyOpencodePlugin;
        xdg.configFile."opencode/plugins/rtk.ts".source = "${rtkPlugins}/opencode.ts";
        home.file.".pi/agent/extensions/rtk.ts".source = "${rtkPlugins}/pi.ts";
        programs.jcode.settings.hooks = {
          pre_tool_transform = getExe rtkTransform;
          pre_tool_transform_timeout_ms = 500;
        };
        xdg.configFile."rtk/config.toml" = {
          force = true;
          source = (pkgs.formats.toml { }).generate "rtk-config.toml" {
            telemetry = {
              enabled = false;
              consent_given = false;
            };
            hooks.exclude_commands = [
              "git push"
              "cat"
              "head"
              "tail"
              "sed"
              "grep"
              "rg"
              "diff"
              "wc"
              "jq"
            ];
          };
        };
        programs.codex = {
          context = agentsMd;
          inherit skills;
          hooks.PreToolUse = [ (rtkHook "codex") ];
        };

        programs.mcp = {
          enable = true;
          servers = {
            nixos = {
              command = getExe mcp-nixos;
              type = "stdio";
            };

            deepwiki = {
              type = "http";
              url = "https://mcp.deepwiki.com/mcp";
            };
            graphify = {
              command = getExe' graphify "graphify-mcp";
              args = [
                "--transport"
                "stdio"
              ];
              type = "stdio";
            };

            context7 = {
              type = "http";
              url = "https://mcp.context7.com/mcp";
              headers = {
                CONTEXT7_API_KEY = "{env:CONTEXT7_API_KEY}";
              };
            };

            github = {
              command = getExe pkgs.github-mcp-server;
              args = [ "stdio" ];
              type = "stdio";
              env = {
                GITHUB_PERSONAL_ACCESS_TOKEN = "{{env:GITHUB_TOKEN}}";
              };
            };

            engram = {
              command = getExe engram;
              args = [
                "mcp"
                "--tools=agent"
              ];
              type = "stdio";
            };

            # NOTE: Taking tooo long to build
            # playwright-mcp = {
            #   command = getExe pkgs.playwright-mcp;
            #   args = [ ];
            #   type = "stdio";
            # };

            paper-search = {
              command = getExe' pkgs.uv "uvx";
              args = [
                "--from"
                "paper-search-mcp"
                "--with"
                "mcp<2"
                "python"
                "-m"
                "paper_search_mcp.server"
              ];
              type = "stdio";
              env = {
                PAPER_SEARCH_MCP_UNPAYWALL_EMAIL = config.accounts.email.accounts.usp.address;
              };
            };
          };
        };
      };
    };
}
