{
  den.aspects.claude-code.homeManager =
    {
      config,
      lib,
      pkgs,
      ...
    }:
    let
      colors = config.lib.stylix.colors.withHashtag;
    in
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
        theme = "custom";
        colors.custom = {
          directory = {
            bg = colors.base02;
            fg = colors.base06;
          };
          git = {
            bg = colors.base01;
            fg = colors.base0B;
          };
          model = {
            bg = colors.base03;
            fg = colors.base0D;
          };
          thinking = {
            bg = colors.base02;
            fg = colors.base0E;
          };
          context = {
            bg = colors.base0D;
            fg = colors.base00;
          };
          contextWarning = {
            bg = colors.base0A;
            fg = colors.base00;
          };
          contextCritical = {
            bg = colors.base08;
            fg = colors.base00;
          };
          block = {
            bg = colors.base01;
            fg = colors.base0D;
          };
          weekly = {
            bg = colors.base01;
            fg = colors.base0C;
          };
          session = {
            bg = colors.base00;
            fg = colors.base0C;
          };
        };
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
