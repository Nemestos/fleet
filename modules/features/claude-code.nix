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

  # A Bash rule matches the command's text only (not `git -C . push -f`): a net, not a boundary.
  denied = [
    "Read(~/.ssh/**)"
    "Read(~/Library/Application Support/sops/age/**)"
    "Bash(git push -f*)"
    "Bash(git push * -f*)"
    "Bash(git push *--force*)"
    "Bash(git reset --hard*)"
    "Bash(git clean *)"
    "Bash(gh pr merge *)"
  ];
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

      programs.claude-code = {
        enable = true;
        package = llmAgents.claude-code;
        # Merged, not owned: /config and /effort keep working; a key removed here stays in the file.
        mutableSettings = true;
        settings = {
          theme = "dark-ansi"; # follows Ghostty's palette
          outputStyle = "Concise";
          # The claude.ai account's skills and plugins cost context and serve nothing here.
          syncClaudeAiSkills = false;
          syncClaudeAiPlugins = false;
          # Checked before auto mode's classifier: what one mistake would make irreversible.
          permissions.deny = denied;
          # Read from the user's file only: a repository cannot widen it.
          autoMode.environment = [
            "$defaults"
            "This Mac is configured declaratively by the fleet repository (~/dev/fleet and its worktrees ~/dev/fleet.<branch>), whose GitHub repository belongs to the user."
            "Nix commands (nix build, eval, run --inputs-from, flake check, nh darwin build) and the binary caches cache.nixos.org and cache.numtide.com are routine here."
          ];
        };

        # Every repository's sessions load it: what holds whatever the project.
        context = ''
          # In every repository

          - Comment only what the code cannot say (a trap, a constraint, a magic value), in one line;
            never restate the line or the name. The rest goes in the commit body.
          - Prefer an existing mechanism (an upstream option, a standard tool, a git hook) to a
            script of your own, and remove what is not needed.
          - Check a rationale against the tool's docs or source before relying on it, and say which
            claims you verified.
        '';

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

        # Claude alone drives the other agents in Herdr: the others do without its skill's context.
        skills =
          config.fleet.codingAgent.skills
          // lib.optionalAttrs config.programs.herdr.desktop.enable {
            herdr-core = config.fleet.herdr.skill;
          };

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

      # A merged file keeps what Claude Code wrote: read the rules back, the guard-rail is their effect.
      fleet.checks.claude-code-guardrails = ''
        settings="$HOME/.claude/settings.json"
        for rule in ${lib.escapeShellArgs denied}; do
          if ! ${lib.getExe pkgs.jq} -e --arg rule "$rule" '.permissions.deny | index($rule)' "$settings" >/dev/null; then
            echo "deny rule missing from $settings: $rule"
            exit 1
          fi
        done
        if ! ${lib.getExe pkgs.jq} -e '.autoMode.environment | index("$defaults")' "$settings" >/dev/null; then
          echo "autoMode.environment drops the classifier's defaults in $settings"
          exit 1
        fi
      '';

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
        if [ ! -s "$HOME/.claude/CLAUDE.md" ]; then
          echo "no user-wide ~/.claude/CLAUDE.md"
          exit 1
        fi
        if ! grep -q '^model: haiku$' "$HOME/.claude/agents/Explore.md"; then
          echo "no Explore subagent on Haiku in ~/.claude/agents"
          exit 1
        fi
      '';
    };
}
