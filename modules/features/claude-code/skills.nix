{ inputs, lib, ... }:
{
  flake-file.inputs = {
    anthropic-skills = {
      url = "github:anthropics/skills";
      flake = false;
    };
    humanizer = {
      url = "github:blader/humanizer";
      flake = false;
    };
  };

  den.aspects.claude-code.skills.homeManager.programs.claude-code.skills =
    lib.genAttrs [
      "docx"
      "pdf"
      "pptx"
      "skill-creator"
      "xlsx"
    ] (name: "${inputs.anthropic-skills}/skills/${name}")
    // {
      humanizer = "${inputs.humanizer}/SKILL.md";
      socratic-tutor = ./socratic-tutor.md;
    };
}
