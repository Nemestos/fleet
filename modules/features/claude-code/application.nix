{ den, lib, ... }:
{
  den.aspects.claude-code.application = {
    includes = [ (den.batteries.unfree [ "claude-code" ]) ];

    homeManager =
      { pkgs, ... }:
      let
        inherit (pkgs.stdenv.hostPlatform) isDarwin;
      in
      {
        # Where the native installer puts the binary.
        home.sessionPath = lib.mkIf isDarwin [ "$HOME/.local/bin" ];

        # Claude Code pastes images through wl-paste on Wayland.
        home.packages = lib.mkIf (!isDarwin) [ pkgs.wl-clipboard ];

        programs.claude-code = {
          enable = true;
          # Installed on macOS by its native installer, which updates itself.
          package = lib.mkIf isDarwin null;
          # Claude Code writes to settings.json.
          mutableSettings = true;
          settings = {
            # Skills and plugins from claude.ai would otherwise load in every session.
            syncClaudeAiSkills = false;
            syncClaudeAiPlugins = false;
            # Gmail, Calendar, Drive and Claude Docs.
            disableClaudeAiConnectors = true;
            theme = "auto";
            model = "opus";
            modelSettings.claude-opus-5-6.effortLevel = "high";
          };
        };
      };
  };
}
