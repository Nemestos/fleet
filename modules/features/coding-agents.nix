# What the machine expects of any coding agent; each agent's feature fills it in (claude-code).
{ lib, ... }:
{
  flake.modules.homeManager.coding-agents.options.fleet.codingAgent.command = lib.mkOption {
    type = lib.types.nullOr lib.types.str;
    default = null;
    example = "opencode";
    description = ''
      Starts the coding agent in the current directory; arguments after it are its first prompt.
      Each agent's feature sets it with `mkDefault`; with several, the host picks one.
    '';
  };
}
