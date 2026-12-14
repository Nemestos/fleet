{ lib, ... }:
let
  # The keys of a Markdown file's frontmatter (`---` first line, flat `key: value` lines).
  frontmatterKeys =
    text:
    let
      parts = lib.splitString "---\n" text;
      header =
        if lib.hasPrefix "---\n" text && builtins.length parts > 2 then builtins.elemAt parts 1 else "";
      fields = lib.filter (line: builtins.match "[A-Za-z-]+:.*" line != null) (
        lib.splitString "\n" header
      );
    in
    map (line: builtins.head (lib.splitString ":" line)) fields;

  # A subagent without these is either not loaded or runs with the main session's model and
  # every tool, which defeats delegating to it.
  missingFields =
    text:
    lib.subtractLists (frontmatterKeys text) [
      "name"
      "description"
      "tools"
      "model"
    ];

  # The repo's own subagents (`.claude/agents/`), loaded only in fleet.
  agentsDir = ../../.claude/agents;
  projectAgents = lib.optionalAttrs (builtins.pathExists agentsDir) (
    lib.mapAttrs'
      (
        file: _:
        lib.nameValuePair (lib.removeSuffix ".md" file) (builtins.readFile (agentsDir + "/${file}"))
      )
      (
        lib.filterAttrs (file: type: type == "regular" && lib.hasSuffix ".md" file) (
          builtins.readDir agentsDir
        )
      )
  );

  # What every session in fleet loads before any work (CLAUDE.md imports AGENTS.md). Past this,
  # it belongs in a skill, an agent, or a comment beside the code it is about.
  contextBudget = 6144;
  contextSize = lib.foldl' (n: file: n + builtins.stringLength (builtins.readFile file)) 0 [
    ../../CLAUDE.md
    ../../AGENTS.md
  ];
in
{
  flake.modules.darwin.claude-code = {
    nixpkgs.config.allowUnfreePackages = [ "claude-code" ];
    # The desktop app; its cask, as nixpkgs has none for macOS. Claude Code comes from nixpkgs.
    homebrew.casks = [ "claude" ];
  };

  flake.modules.homeManager.claude-code =
    { pkgs, ... }:
    {
      programs.claude-code = {
        enable = true;
        # Merged into the writable settings.json, so /config and /effort keep working.
        mutableSettings = true;
        settings = {
          theme = "dark-ansi"; # the terminal's palette: Ghostty's Gruvbox
          outputStyle = "Concise"; # built-in: results first, no preamble or narration
          # The claude.ai account's skills and plugins (widgets, office files, morning brief…)
          # cost context in every session and serve nothing here. Disabled, the synced copies go
          # to ~/.claude/skills/.trash at the next launch.
          syncClaudeAiSkills = false;
          syncClaudeAiPlugins = false;
        };

        # User-wide: replaces the built-in Explore, which runs on the main session's model since
        # v2.1.198. Searching needs no Opus. Fleet's own subagents are in the repo (.claude/agents).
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

      # The claude.ai account's MCP connectors (Gmail, Drive, Docs, artifacts…), all or nothing.
      # An environment variable: the same key under settings.json's `env` is reported ignored.
      home.sessionVariables.ENABLE_CLAUDEAI_MCP_SERVERS = "false";

      # A clean login shell, since a shell started from a session inherits
      # __HM_SESS_VARS_SOURCED and skips new session variables.
      fleet.checks.claude-code-context = ''
        settings="$HOME/.claude/settings.json"
        for key in syncClaudeAiSkills syncClaudeAiPlugins; do
          if [ "$(${lib.getExe pkgs.jq} -r ".$key" "$settings")" != false ]; then
            echo "$key is not false in $settings"
            exit 1
          fi
        done
        user=$(id -un)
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

  flake.tests.claude-code = {
    "test frontmatterKeys reads the keys between the --- lines only" = {
      expr = frontmatterKeys "---\nname: a\ndescription: b: c\n---\n\nbody: not a key\n";
      expected = [
        "name"
        "description"
      ];
    };
    "test frontmatterKeys: no frontmatter, no keys" = {
      expr = frontmatterKeys "name: a\n";
      expected = [ ];
    };
    "test missingFields lists what a subagent lacks" = {
      expr = missingFields "---\nname: a\ndescription: b\n---\n";
      expected = [
        "tools"
        "model"
      ];
    };
    "test each project subagent declares its name, description, tools and model" = {
      expr = lib.mapAttrs (_: missingFields) projectAgents;
      expected = {
        nix-check = [ ];
        nix-lookup = [ ];
      };
    };
    "test the context loaded at every session fits its budget (bytes over)" = {
      expr = lib.max 0 (contextSize - contextBudget);
      expected = 0;
    };
  };
}
