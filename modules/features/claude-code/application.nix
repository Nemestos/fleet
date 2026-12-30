{
  # NixOS cannot run the natively installed binary without it.
  den.aspects.claude-code.application.provides.to-hosts.nixos.programs.nix-ld.enable = true;

  den.aspects.claude-code.application.homeManager = {
    # Where the native installer puts the binary.
    home.sessionPath = [ "$HOME/.local/bin" ];

    programs.claude-code = {
      enable = true;
      # Installed by its native installer, which updates itself.
      package = null;
      # Claude Code writes to settings.json.
      mutableSettings = true;
      # Skills and plugins from claude.ai would otherwise load in every session.
      settings.syncClaudeAiSkills = false;
      settings.syncClaudeAiPlugins = false;
      # Gmail, Calendar, Drive and Claude Docs.
      settings.disableClaudeAiConnectors = true;
      settings.theme = "auto";
      settings.model = "opus";
      settings.modelSettings.claude-opus-5-6.effortLevel = "high";
    };
  };
}
