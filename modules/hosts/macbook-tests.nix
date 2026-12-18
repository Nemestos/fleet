# The host's integration tests, on its evaluated configuration (what belongs here: AGENTS.md).
{
  config,
  lib,
  ...
}:
let
  inherit (config.flake.meta) owner;
  system = config.flake.darwinConfigurations.macbook.config;
  home = system.home-manager.users.${owner.username};
  # The assertions that fail once `modules` take something away from the host.
  failingWith =
    modules:
    map (a: a.message) (
      lib.filter (a: !a.assertion)
        (config.flake.darwinConfigurations.macbook.extendModules { inherit modules; }).config.assertions
    );
  without = hmOption: [
    { home-manager.users.${owner.username}.programs.${hmOption}.enable = lib.mkForce false; }
  ];
  withoutHerdr = [
    { home-manager.users.${owner.username}.programs.herdr.desktop.enable = lib.mkForce false; }
  ];
  # The host choosing otherwise, at its own priority: mkForce would hide a feature without mkDefault.
  homeWithHost =
    choices:
    (config.flake.darwinConfigurations.macbook.extendModules {
      modules = [
        {
          home-manager.sharedModules = lib.mkForce (
            map (
              module: if lib.isAttrs module && module ? fleet then lib.recursiveUpdate module choices else module
            ) system.home-manager.sharedModules
          );
        }
      ];
    }).config.home-manager.users.${owner.username};
in
{
  flake.tests.macbook-integration = {
    "test every assertion holds" = {
      expr = failingWith [ ];
      expected = [ ];
    };
    "test casks without Homebrew are reported, not skipped" = {
      # The cask list itself is the next test's.
      expr = map (lib.hasPrefix "macbook: casks need the homebrew feature: ") (failingWith [
        { homebrew.enable = lib.mkForce false; }
      ]);
      expected = [ true ];
    };
    "test the features built on Claude Code say so without it" = {
      expr = failingWith (without "claude-code");
      expected = [
        "${owner.username} profile: codexbar: needs the claude-code feature (its Claude source)."
        "${owner.username} profile: claude-statusline: needs the claude-code feature."
      ];
    };
    "test the worktree shortcuts say so without herdr" = {
      expr = failingWith withoutHerdr;
      expected = [ "${owner.username} profile: worktrees: needs the herdr feature (wtab)." ];
    };
    "test 1Password's SSH agent and commit signing say so without ssh and git" = {
      expr = {
        ssh = failingWith (without "ssh");
        git = failingWith (without "git");
      };
      expected = {
        ssh = [ "${owner.username} profile: one-password: needs the ssh feature (its SSH agent)." ];
        git = [ "${owner.username} profile: one-password: needs the git feature (commit signing)." ];
      };
    };
    "test the login shell says so when nix-darwin does not manage the owner" = {
      expr = failingWith [ { users.knownUsers = lib.mkForce [ ]; } ];
      expected = [
        "fish: ${owner.username} must be in users.knownUsers (the owner feature) for its login shell to be set."
      ];
    };
    "test nh's cleaning daemon finds Determinate's Nix" = {
      expr = lib.hasPrefix "/nix/var/nix/profiles/default/bin:" (
        system.launchd.daemons.nh-clean.serviceConfig.EnvironmentVariables.PATH or ""
      );
      expected = true;
    };
    # Activation removes undeclared casks (homebrew.nix's cleanup): one lost here removes its app.
    "test the casks are exactly the declared apps" = {
      expr = lib.sort lib.lessThan (map (cask: cask.name) system.homebrew.casks);
      expected = [
        "1password"
        "capso"
        "claude"
        "codexbar"
        "firefox"
        "obsidian"
        "stremio"
      ];
    };
    # What `cleanup` does shows on the machine only once an undeclared cask is there.
    "test activation uninstalls undeclared casks, without zapping their data" =
      let
        activation = system.system.activationScripts.homebrew.text;
      in
      {
        expr = {
          uninstalls =
            lib.hasInfix "brew bundle --file=" activation && lib.hasInfix " --force-cleanup" activation;
          zaps = lib.hasInfix " --zap" activation;
        };
        expected = {
          uninstalls = true;
          zaps = false;
        };
      };
    "test the Dock pins the everyday apps" = {
      expr = map (app: app.tile-data.file-data._CFURLString) system.system.defaults.dock.persistent-apps;
      expected = [
        "/Users/${owner.username}/Applications/Home Manager Apps/Ghostty.app"
        "/Users/${owner.username}/Applications/Home Manager Apps/Herdr.app"
        "/Users/${owner.username}/Applications/Home Manager Apps/Zed.app"
        "/Applications/Obsidian.app"
        "/Applications/Firefox.app"
        "/Applications/Claude.app"
        "/Applications/1Password.app"
        "/Applications/Stremio.app"
      ];
    };
    "test the worktree shortcuts open the agent the host picks, and no other" =
      let
        fake = homeWithHost { fleet.codingAgent.command = "fake-agent"; };
      in
      {
        expr = {
          inherit (fake.programs.fish.shellAbbrs) wsc;
          functions = lib.mapAttrs (
            _: function: lib.hasInfix "fake-agent" function.body && !lib.hasInfix "claude" function.body
          ) { inherit (fake.programs.fish.functions) wtab; };
        };
        expected = {
          wsc = "wt switch --create -x fake-agent";
          functions = {
            wtab = true;
          };
        };
      };
    "test claude -w and isolated subagents go through wt" = {
      expr = home.programs.worktrunk.claudeCodeIntegration.enable;
      expected = true;
    };
    # Home-manager activates before sops-nix writes /run/secrets: a step there reads the previous value.
    "test CodexBar takes the OpenCode key once sops has written it" =
      let
        activation = system.system.activationScripts.postActivation.text;
        consumer = "set-api-key --provider opencodego";
      in
      {
        expr = {
          consumed = lib.hasInfix consumer activation;
          afterSops = lib.hasInfix "sops-install-secrets" (lib.head (lib.splitString consumer activation));
        };
        expected = {
          consumed = true;
          afterSops = true;
        };
      };
    "test each agent reads the shared skills from its own directory" = {
      expr = lib.sort lib.lessThan (
        lib.filter (lib.hasSuffix "/socratic-tutor") (
          lib.mapAttrsToList (_: file: file.target) home.home.file
        )
      );
      expected = [
        ".claude/skills/socratic-tutor"
        ".config/opencode/skills/socratic-tutor"
        ".omp/agent/skills/socratic-tutor"
      ];
    };
    # Built plugins (nixd-lsp) are left out: evaluation cannot look inside them.
    "test each plugin taken from the pinned marketplace is a plugin there" = {
      expr = lib.attrNames (
        lib.filterAttrs (
          _: plugin: !lib.isDerivation plugin && !builtins.pathExists "${plugin}/.claude-plugin"
        ) home.programs.claude-code.plugins
      );
      expected = [ ];
    };
    # The orchestrator alone pays herdr-core's skill in context; its workers' roles are herdr-core templates.
    "test Claude gets herdr-core's skill and the workers their roles, only with herdr" =
      let
        herdrFiles =
          user:
          lib.sort lib.lessThan (
            lib.filter (lib.hasInfix "herdr") (lib.mapAttrsToList (_: file: file.target) user.home.file)
          );
        withoutHerdrSystem = config.flake.darwinConfigurations.macbook.extendModules {
          modules = withoutHerdr;
        };
      in
      {
        expr = {
          present = herdrFiles home;
          absent = herdrFiles withoutHerdrSystem.config.home-manager.users.${owner.username};
        };
        expected = {
          present = [
            ".claude/skills/herdr-core"
            ".config/herdr-app/themes/gruvbox-dark.json"
            ".config/herdr-app/themes/gruvbox-light.json"
            ".config/herdr-core/templates/implementer.md"
            ".config/herdr-core/templates/reviewer.md"
          ];
          absent = [ ];
        };
      };
    "test the style's font reaches the terminal and the editor" =
      let
        styled = homeWithHost { fleet.style.font = "Fake Mono"; };
      in
      {
        expr = {
          ghostty = styled.programs.ghostty.settings.font-family;
          zed = styled.programs.zed-editor.userSettings.buffer_font_family;
          zedTerminal = styled.programs.zed-editor.userSettings.terminal.font_family;
          herdr = styled.programs.herdr.desktop.settings.font;
        };
        expected = {
          ghostty = [ "Fake Mono" ];
          zed = "Fake Mono";
          zedTerminal = "Fake Mono";
          herdr = "Fake Mono";
        };
      };
    # Herdr knows no gruvbox: a theme it is not given a file for is none of its own.
    "test herdr's light and dark themes are files it is given" = {
      expr = lib.mapAttrs (
        _: name: home.xdg.configFile ? "herdr-app/themes/${name}.json"
      ) home.programs.herdr.desktop.settings.theme;
      expected = {
        light = true;
        dark = true;
      };
    };
    # Pinned like the casks: changing one migrates state that cannot be migrated back.
    "test the state versions stay those of the first activation" = {
      expr = [
        system.system.stateVersion
        home.home.stateVersion
      ];
      expected = [
        6
        "26.11"
      ];
    };
  };
}
