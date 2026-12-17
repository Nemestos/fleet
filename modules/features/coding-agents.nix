# What the machine expects of any coding agent; each agent's feature fills it in (claude-code).
{ lib, ... }:
{
  flake.modules.homeManager.coding-agents.options.fleet.codingAgent = {
    command = lib.mkOption {
      type = lib.types.str;
      example = "opencode";
      description = ''
        Starts the coding agent in the current directory; arguments after it are its first prompt.
        Each agent's feature sets it with `mkDefault`; with several, the host picks one.
      '';
    };
    skills = lib.mkOption {
      type = lib.types.attrsOf lib.types.path;
      default = { };
      description = ''
        User-wide skills (Agent Skills folders, each holding a SKILL.md), by name. A skill's feature
        adds it; each agent's feature installs them where that agent reads them.
      '';
    };
  };
}
