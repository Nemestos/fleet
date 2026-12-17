{ inputs, ... }:
{
  flake.modules.homeManager.socratic-tutor.fleet.codingAgent.skills.socratic-tutor =
    "${inputs.janestreet-agent-skills}/socratic-tutor";
}
