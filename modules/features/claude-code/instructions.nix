{ inputs, ... }:
{
  flake-file.inputs.humanizer = {
    url = "github:blader/humanizer";
    flake = false;
  };

  den.aspects.claude-code.instructions.homeManager.programs.claude-code = {
    context = ./instructions.md;
    skills.humanizer = "${inputs.humanizer}/SKILL.md";
  };
}
