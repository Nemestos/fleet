# The repo's files for coding agents: `.agents/` for any agent, `.claude/` adapts it to Claude Code.
{ lib, ... }:
let
  skills = lib.filterAttrs (_: type: type == "directory") (builtins.readDir ../../.agents/skills);

  # Loaded by every session: past this, it belongs in a skill, an agent or the code.
  contextBudget = 6144;
  contextSize = lib.foldl' (n: file: n + builtins.stringLength (builtins.readFile file)) 0 [
    ../../CLAUDE.md
    ../../AGENTS.md
  ];
in
{
  flake.tests.agents = {
    # A symlinked skill folder is documented; a symlinked .claude/skills is not.
    "test Claude Code reads every shared skill, each linked from .claude/skills" = {
      expr = builtins.readDir ../../.claude/skills;
      expected = lib.mapAttrs (_: _: "symlink") skills;
    };
    "test the context loaded at every session fits its budget (bytes over)" = {
      expr = lib.max 0 (contextSize - contextBudget);
      expected = 0;
    };
  };
}
