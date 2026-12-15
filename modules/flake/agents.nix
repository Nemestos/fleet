# The repo's files for coding agents: `.agents/` for any agent, `.claude/` adapts it to Claude Code.
{ lib, ... }:
let
  # Flat `key: value` lines between the leading `---` lines.
  frontmatter =
    text:
    let
      parts = lib.splitString "---\n" text;
      header =
        if lib.hasPrefix "---\n" text && builtins.length parts > 2 then builtins.elemAt parts 1 else "";
      fields = lib.filter (line: builtins.match "[A-Za-z-]+:.*" line != null) (
        lib.splitString "\n" header
      );
      field =
        line:
        let
          kv = lib.splitString ":" line;
        in
        lib.nameValuePair (builtins.head kv) (lib.trim (lib.concatStringsSep ":" (builtins.tail kv)));
    in
    builtins.listToAttrs (map field fields);

  # https://agentskills.io/specification: what makes other agents skip or misname a skill.
  skillProblems =
    dir: text:
    let
      fm = frontmatter text;
      name = fm.name or "";
      description = fm.description or "";
    in
    lib.optional (name != dir) "name '${name}' is not its directory '${dir}'"
    ++ lib.optional (
      builtins.stringLength name > 64 || builtins.match "[a-z0-9]+(-[a-z0-9]+)*" name == null
    ) "name '${name}' is not lowercase words joined by single hyphens, at most 64 characters"
    ++ lib.optional (
      description == "" || builtins.stringLength description > 1024
    ) "description empty or over 1024 characters";

  # Without them a Claude Code subagent is not loaded, or runs on the main model with every tool.
  missingFields =
    text:
    lib.subtractLists (lib.attrNames (frontmatter text)) [
      "name"
      "description"
      "tools"
      "model"
    ];

  markdownIn =
    dir:
    lib.mapAttrs'
      (file: _: lib.nameValuePair (lib.removeSuffix ".md" file) (builtins.readFile (dir + "/${file}")))
      (
        lib.filterAttrs (file: type: type == "regular" && lib.hasSuffix ".md" file) (builtins.readDir dir)
      );

  skillsDir = ../../.agents/skills;
  skills = lib.mapAttrs (dir: _: builtins.readFile (skillsDir + "/${dir}/SKILL.md")) (
    lib.filterAttrs (_: type: type == "directory") (builtins.readDir skillsDir)
  );
  claudeAgents = markdownIn ../../.claude/agents;

  # Loaded by every session: past this, it belongs in a skill, an agent or the code.
  contextBudget = 6144;
  contextSize = lib.foldl' (n: file: n + builtins.stringLength (builtins.readFile file)) 0 [
    ../../CLAUDE.md
    ../../AGENTS.md
  ];
in
{
  flake.tests.agents = {
    "test frontmatter reads the keys and values between the --- lines only" = {
      expr = frontmatter "---\nname: a\ndescription: b: c\n---\n\nbody: not a key\n";
      expected = {
        name = "a";
        description = "b: c";
      };
    };
    "test frontmatter: none, no keys" = {
      expr = frontmatter "name: a\n";
      expected = { };
    };
    "test skillProblems: a valid skill has none" = {
      expr = skillProblems "nix-check" "---\nname: nix-check\ndescription: d\n---\n";
      expected = [ ];
    };
    "test skillProblems: name differs from its directory, uppercase, no description" = {
      expr = builtins.length (skillProblems "nix-check" "---\nname: Nix-Check\n---\n");
      expected = 3;
    };
    "test missingFields lists what a subagent lacks" = {
      expr = missingFields "---\nname: a\ndescription: b\n---\n";
      expected = [
        "tools"
        "model"
      ];
    };
    "test every skill follows the Agent Skills spec" = {
      expr = lib.mapAttrs skillProblems skills;
      expected = {
        activate = [ ];
        new-feature = [ ];
        nix-check = [ ];
        nix-lookup = [ ];
      };
    };
    # A symlinked skill folder is documented; a symlinked .claude/skills is not.
    "test Claude Code reads every shared skill, each linked from .claude/skills" = {
      expr = builtins.readDir ../../.claude/skills;
      expected = lib.mapAttrs (_: _: "symlink") skills;
    };
    "test each Claude Code subagent declares its name, description, tools and model" = {
      expr = lib.mapAttrs (_: missingFields) claudeAgents;
      expected = {
        nix-check = [ ];
        nix-lookup = [ ];
      };
    };
    "test each Claude Code subagent runs the shared skill of its name" = {
      expr = lib.mapAttrs (name: text: (frontmatter text).skills or null == name) claudeAgents;
      expected = {
        nix-check = true;
        nix-lookup = true;
      };
    };
    "test the context loaded at every session fits its budget (bytes over)" = {
      expr = lib.max 0 (contextSize - contextBudget);
      expected = 0;
    };
  };
}
