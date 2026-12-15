{ inputs, lib, ... }:
let
  # Flat `key: value` lines between the leading `---` lines.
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

  # Without them a subagent is not loaded, or runs on the main model with every tool.
  missingFields =
    text:
    lib.subtractLists (frontmatterKeys text) [
      "name"
      "description"
      "tools"
      "model"
    ];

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

  # Loaded by every session: past this, it belongs in a skill, an agent or the code.
  contextBudget = 6144;
  contextSize = lib.foldl' (n: file: n + builtins.stringLength (builtins.readFile file)) 0 [
    ../../CLAUDE.md
    ../../AGENTS.md
  ];
in
{
  flake.modules.darwin.claude-code = {
    nixpkgs.config.allowUnfreePackages = [ "claude-code" ];
    # The desktop app: nixpkgs has none for macOS.
    homebrew.casks = [ "claude" ];
  };

  flake.modules.homeManager.claude-code =
    { pkgs, ... }:
    {
      programs.claude-code = {
        enable = true;
        # Merged, not owned: /config and /effort keep working.
        mutableSettings = true;
        settings = {
          theme = "dark-ansi"; # follows Ghostty's palette
          outputStyle = "Concise";
          # The claude.ai account's skills and plugins cost context and serve nothing here.
          syncClaudeAiSkills = false;
          syncClaudeAiPlugins = false;
        };

        plugins.claude-md-management = "${inputs.claude-plugins-official}/plugins/claude-md-management";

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
