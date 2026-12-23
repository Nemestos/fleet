{ den, ... }:
{
  den.aspects.opencode = {
    includes = [ den.aspects.secrets ];

    homeManager =
      { config, ... }:
      let
        mainModel = "openai/gpt-6.2-sol";
      in
      {
        sops.secrets.opencode-api-key = { };

        # OpenCode also reads the skills and CLAUDE.md that the claude-code aspect
        # puts in ~/.claude: declaring them here would duplicate them.
        programs.opencode = {
          enable = true;
          settings = {
            # Billed to the ChatGPT plan, once signed in: `opencode auth login openai`.
            model = mainModel;
            # The Go models that cover the most requests for their role.
            agents = {
              plan.model = "${mainModel}#high";
              general.model = "opencode-go/glm-5.3";
              explore.model = "opencode-go/hy4-flash#none";
            };
            providers.opencode-go.settings.apiKey = "{file:${config.sops.secrets.opencode-api-key.path}}";
            # Free models, some of which train on prompts.
            policies = [
              {
                action = "provider.use";
                resource = "opencode";
                effect = "deny";
              }
            ];
          };
        };
      };
  };
}
