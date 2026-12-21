{ den, ... }:
{
  den.aspects.claude-code = {
    # Powerline separators. The terminal has to be set to use this font.
    includes = [ den.aspects.nerd-font ];

    homeManager =
      {
        lib,
        pkgs,
        ...
      }:
      {
        programs.claude-code = {
          enable = true;
          # Claude Code comes from its native installer, which updates itself.
          package = null;
          # Claude Code writes to settings.json (`/config`, `/model`, plugins).
          mutableSettings = true;

          settings.statusLine = {
            type = "command";
            command = lib.getExe pkgs.claude-powerline;
          };
        };

        xdg.configFile."claude-powerline/config.json".text = builtins.toJSON {
          theme = "dark";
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
  };
}
