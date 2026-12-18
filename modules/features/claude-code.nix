{ inputs, lib, ... }:
let
  # Diagnostics after each edit of a .nix file, and the LSP tool (definitions, references).
  nixdPlugin = nixd: {
    name = "nixd-lsp";
    version = "1.0.0";
    description = "Nix language server (nixd)";
    lspServers.nixd = {
      command = nixd;
      extensionToLanguage.".nix" = "nix";
    };
  };

  official = name: "${inputs.claude-plugins-official}/plugins/${name}";
in
{
  flake.modules.homeManager.claude-code =
    {
      config,
      llmAgents,
      pkgs,
      ...
    }:
    {
      fleet.codingAgent.command = lib.mkDefault "claude";

      # `claude -w` and subagents' `isolation: worktree` go through `wt`.
      programs.worktrunk.claudeCodeIntegration.enable = config.programs.worktrunk.enable;

      # Its session identity, for herdr to resume it after a restart.
      home.file.".claude/hooks/herdr-agent-state.sh" = lib.mkIf config.programs.herdr.enable {
        source = "${config.fleet.herdr.integration "claude"}/.claude/hooks/herdr-agent-state.sh";
      };
      fleet.checks.claude-code-herdr-integration = lib.mkIf config.programs.herdr.enable ''
        if ! herdr integration status | grep -q '^claude: current'; then
          herdr integration status | grep '^claude:'
          exit 1
        fi
        # Merged into a file Claude Code also writes: an activation could lose it.
        if ! ${lib.getExe pkgs.jq} -e '[.hooks.SessionStart[]?.hooks[]?.command] | any(contains("herdr-agent-state.sh"))' \
          "$HOME/.claude/settings.json" >/dev/null; then
          echo "no herdr SessionStart hook in ~/.claude/settings.json"
          exit 1
        fi
      '';

      programs.claude-code = {
        enable = true;
        package = llmAgents.claude-code;
        # Merged, not owned: /config and /effort keep working.
        mutableSettings = true;
        settings = {
          theme = "dark-ansi"; # follows Ghostty's palette
          outputStyle = "Concise";
          # The claude.ai account's skills and plugins cost context and serve nothing here.
          syncClaudeAiSkills = false;
          syncClaudeAiPlugins = false;
          # What `herdr integration install claude` adds.
          hooks.SessionStart = lib.mkIf config.programs.herdr.enable [
            {
              matcher = "^(startup|resume|clear|compact|fork)$";
              hooks = [
                {
                  type = "command";
                  command = "bash '${config.home.homeDirectory}/.claude/hooks/herdr-agent-state.sh' session";
                  timeout = 10;
                }
              ];
            }
          ];
        };

        plugins = {
          claude-md-management = official "claude-md-management";
          # Turns a correction into a rule its hooks enforce (/hookify).
          hookify = official "hookify";
          # comment-analyzer flags comments that restate or contradict the code.
          pr-review-toolkit = official "pr-review-toolkit";
          nixd-lsp = pkgs.writeTextDir ".claude-plugin/plugin.json" (
            builtins.toJSON (nixdPlugin (lib.getExe pkgs.nixd))
          );
        };

        # Claude alone drives the other agents in herdr: the others do without its skill's context.
        skills =
          config.fleet.codingAgent.skills
          // lib.optionalAttrs config.programs.herdr.enable { herdr = config.fleet.herdr.skill; };

        # The built-in Explore runs on the main model since v2.1.198: searching needs no Opus.
        agents.Explore = ''
          ---
          name: Explore
          description: Read-only search agent for broad fan-out searches — when answering means sweeping many files, directories, or naming conventions and you only need the conclusion, not the file dumps. Say how thorough to be: "quick", "medium" or "very thorough".
          tools: Read, Grep, Glob, Bash
          model: haiku
          ---

          You search and report; you never change anything. Bash is for read-only commands only
          (ls, git log/show/grep, rg, nix eval): no edits, commits, installs or network writes.

          Answer with the conclusion first, then the evidence as `path:line` with only the lines
          that matter. Say what you did not find and where you looked, so the caller does not
          search again.
        '';
      };

      # The claude.ai connectors; ignored under settings.json's `env`.
      home.sessionVariables.ENABLE_CLAUDEAI_MCP_SERVERS = "false";

      fleet.checks.claude-code-plugins = ''
        list=$(${lib.getExe config.programs.claude-code.finalPackage} plugin list 2>&1)
        for plugin in ${toString (lib.attrNames config.programs.claude-code.plugins)}; do
          if ! grep -A4 "$plugin@" <<<"$list" | grep -q loaded; then
            echo "plugin $plugin not loaded"
            exit 1
          fi
        done
      '';

      fleet.checks.claude-code-skills = lib.concatMapStrings (name: ''
        if [ ! -f "$HOME/.claude/skills/${name}/SKILL.md" ]; then
          echo "skill ${name} not in ~/.claude/skills"
          exit 1
        fi
      '') (lib.attrNames config.fleet.codingAgent.skills);

      fleet.checks.claude-code-context = ''
        settings="$HOME/.claude/settings.json"
        for key in syncClaudeAiSkills syncClaudeAiPlugins; do
          if [ "$(${lib.getExe pkgs.jq} -r ".$key" "$settings")" != false ]; then
            echo "$key is not false in $settings"
            exit 1
          fi
        done
        user=$(id -un)
        # A clean login shell: one started from a session skips new session variables.
        connectors=$(env -i HOME="$HOME" USER="$user" TERM=xterm PATH=/usr/bin:/bin \
          "/etc/profiles/per-user/$user/bin/fish" -l -i -c "echo \$ENABLE_CLAUDEAI_MCP_SERVERS")
        if [ "$connectors" != false ]; then
          echo "ENABLE_CLAUDEAI_MCP_SERVERS in a login shell: '$connectors'"
          exit 1
        fi
        if ! grep -q '^model: haiku$' "$HOME/.claude/agents/Explore.md"; then
          echo "no Explore subagent on Haiku in ~/.claude/agents"
          exit 1
        fi
      '';
    };
}
