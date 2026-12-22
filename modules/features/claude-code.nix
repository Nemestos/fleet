{
  den.aspects.claude-code.homeManager =
    {
      lib,
      pkgs,
      ...
    }:
    {
      # Where the native installer puts the binary.
      home.sessionPath = [ "$HOME/.local/bin" ];

      programs.claude-code = {
        enable = true;
        # Installed by its native installer, which updates itself.
        package = null;
        # Claude Code writes to settings.json.
        mutableSettings = true;

        settings.statusLine = {
          type = "command";
          command = lib.getExe pkgs.claude-powerline;
        };
      };

      xdg.configFile."claude-powerline/config.json".text = builtins.toJSON {
        # Not covered by Stylix: keep in sync with the theme aspect.
        theme = "gruvbox";
        display = {
          style = "powerline";
          autoWrap = true;
          lines = [
            {
              segments = {
                directory = {
                  enabled = true;
                  style = "fish";
                };
                git = {
                  enabled = true;
                  showWorkingTree = true;
                };
                model.enabled = true;
                thinking.enabled = true;
              };
            }
            {
              segments = {
                context = {
                  enabled = true;
                  displayStyle = "blocks";
                };
                block.enabled = true;
                weekly.enabled = true;
                session = {
                  enabled = true;
                  type = "tokens";
                };
              };
            }
          ];
        };
      };
    };
}
