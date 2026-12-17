# What features add up to, from the evaluated configuration; unit tests stay beside each feature.
{
  config,
  lib,
  ...
}:
let
  inherit (config.flake.meta) owner;
  system = config.flake.darwinConfigurations.macbook.config;
  home = system.home-manager.users.${owner.username};
  # The owner's home-manager evaluation: its options and module arguments, beyond its config.
  homeEvaluation =
    config.flake.darwinConfigurations.macbook.options.home-manager.users.valueMeta.attrs.${owner.username}.configuration;
  inherit (homeEvaluation._module.args) llmAgents;
  # The features that define a home-manager option, whichever value wins.
  featuresSetting =
    path:
    map (
      definition: lib.last (lib.splitString "." definition.file)
    ) (lib.getAttrFromPath path homeEvaluation.options).definitionsWithLocations;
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
    "test the worktree shortcuts say so without Ghostty" = {
      expr = failingWith (without "ghostty");
      expected = [ "${owner.username} profile: worktrees: needs the ghostty feature (wtab, wsplit)." ];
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
    "test the worktrees feature enables the direnv its devShell hook runs, without fish's" = {
      expr = builtins.elem "worktrees" (featuresSetting [
        "programs"
        "direnv"
        "enable"
      ]);
      expected = true;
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
        "/Users/${owner.username}/Applications/Home Manager Apps/Zed.app"
        "/Applications/Obsidian.app"
        "/Applications/Firefox.app"
        "/Applications/Claude.app"
        "/Applications/1Password.app"
        "/Applications/Stremio.app"
      ];
    };
    "test the owner logs in to fish, as a user nix-darwin manages" = {
      expr = {
        shell = lib.getName system.users.users.${owner.username}.shell;
        known = builtins.elem owner.username system.users.knownUsers;
      };
      expected = {
        shell = "fish";
        known = true;
      };
    };
    "test Claude Code's status line is llm-agents.nix's ccstatusline, not worktrunk's" = {
      expr = {
        ccstatusline = lib.hasPrefix "${lib.getExe llmAgents.ccstatusline} " home.programs.claude-code.settings.statusLine.command;
        worktrunk = home.programs.worktrunk.claudeCodeIntegration.statusLine;
      };
      expected = {
        ccstatusline = true;
        worktrunk = false;
      };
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
          ) { inherit (fake.programs.fish.functions) wtab wsplit; };
        };
        expected = {
          wsc = "wt switch --create -x fake-agent";
          functions = {
            wtab = true;
            wsplit = true;
          };
        };
      };
    "test claude -w and isolated subagents go through wt" = {
      expr = home.programs.worktrunk.claudeCodeIntegration.enable;
      expected = true;
    };
    "test the terminal and the editor use the installed Nerd Font" = {
      expr = {
        installed = builtins.elem "nerd-fonts-hack" (map lib.getName system.fonts.packages);
        ghostty = home.programs.ghostty.settings.font-family;
        zed = home.programs.zed-editor.userSettings.buffer_font_family;
        zedTerminal = home.programs.zed-editor.userSettings.terminal.font_family;
      };
      expected = {
        installed = true;
        ghostty = [ "Hack Nerd Font" ];
        zed = "Hack Nerd Font";
        zedTerminal = "Hack Nerd Font";
      };
    };
    "test fleet-verify checks what each feature promises" = {
      expr = lib.attrNames home.fleet.checks;
      expected = [
        "capso-agent-loaded"
        "capso-export-location"
        "claude-code-context"
        "claude-code-plugins"
        "claude-code-skills"
        "claude-statusline-renders"
        "codexbar-agent-loaded"
        "codexbar-claude-source"
        "codexbar-opencodego-enabled"
        "codexbar-opencodego-key"
        "fish-login-shell"
        "homebrew-casks-installed"
        "macos-dock-apps"
        "nix-clean-daemon-loaded"
        "nix-numtide-cache"
        "omp-opencode-key"
        "omp-runs"
        "omp-settings"
        "omp-skills"
        "one-password-commit-signing"
        "secrets-decrypted"
        "security-firewall"
        "security-sudo-cache"
        "security-sudo-touch-id"
        "ssh-github-strict-host-key"
        "style-font-installed"
      ];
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
    "test the menu bar apps start at login, without the bundle id macOS ignores" = {
      expr = lib.genAttrs [ "capso" "codexbar" ] (name: {
        inherit (home.launchd.agents.${name}) enable;
        inherit (home.launchd.agents.${name}.config) RunAtLoad;
        bundle = home.launchd.agents.${name}.config.AssociatedBundleIdentifiers or null;
      });
      expected = lib.genAttrs [ "capso" "codexbar" ] (_: {
        enable = true;
        RunAtLoad = true;
        bundle = null;
      });
    };
    "test each agent reads the shared skills from its own directory" = {
      expr = lib.sort lib.lessThan (
        lib.filter (lib.hasSuffix "/socratic-tutor") (
          lib.mapAttrsToList (_: file: file.target) home.home.file
        )
      );
      expected = [
        ".claude/skills/socratic-tutor"
        ".omp/agent/skills/socratic-tutor"
      ];
    };
    "test the official plugins come from the pinned marketplace" = {
      expr =
        map (name: builtins.pathExists "${home.programs.claude-code.plugins.${name}}/.claude-plugin")
          [
            "claude-md-management"
            "hookify"
            "pr-review-toolkit"
          ];
      expected = [
        true
        true
        true
      ];
    };
    "test the style's font reaches the terminal and the editor" =
      let
        styled =
          (config.flake.darwinConfigurations.macbook.extendModules {
            modules = [ { home-manager.users.${owner.username}.fleet.style.font = "Fake Mono"; } ];
          }).config.home-manager.users.${owner.username};
      in
      {
        expr = {
          ghostty = styled.programs.ghostty.settings.font-family;
          zed = styled.programs.zed-editor.userSettings.buffer_font_family;
          zedTerminal = styled.programs.zed-editor.userSettings.terminal.font_family;
        };
        expected = {
          ghostty = [ "Fake Mono" ];
          zed = "Fake Mono";
          zedTerminal = "Fake Mono";
        };
      };
  };
}
