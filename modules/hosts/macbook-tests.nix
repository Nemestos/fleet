# What features add up to, from the evaluated configuration; unit tests stay beside each feature.
{
  config,
  inputs,
  lib,
  ...
}:
let
  inherit (config.flake.meta) owner;
  system = config.flake.darwinConfigurations.macbook.config;
  home = system.home-manager.users.${owner.username};
  llmAgents = inputs.llm-agents.packages.${system.nixpkgs.hostPlatform.system};
in
{
  flake.tests.macbook-integration = {
    "test every assertion holds" = {
      expr = map (a: a.message) (lib.filter (a: !a.assertion) system.assertions);
      expected = [ ];
    };
    "test Nix substitutes from numtide's cache, where llm-agents.nix's packages are built" = {
      expr = {
        substituters = system.determinateNix.customSettings.extra-substituters or [ ];
        keys = system.determinateNix.customSettings.extra-trusted-public-keys or [ ];
      };
      expected = {
        substituters = [ "https://cache.numtide.com" ];
        keys = [ "niks3.numtide.com-1:DTx8wZduET09hRmMtKdQDxNNthLQETkc/yaX7M4qK0g=" ];
      };
    };
    "test nh cleans weekly, as root, with nix-clean's retention and Determinate's Nix" = {
      expr =
        let
          daemon = system.launchd.daemons.nh-clean or { };
        in
        {
          command = lib.hasSuffix "/bin/nh clean all --keep 5 --keep-since 14d" (daemon.command or "");
          path = lib.hasPrefix "/nix/var/nix/profiles/default/bin:" (
            daemon.serviceConfig.EnvironmentVariables.PATH or ""
          );
          interval = map (lib.filterAttrs (_: v: v != null)) (
            daemon.serviceConfig.StartCalendarInterval or [ ]
          );
          abbr = home.programs.fish.shellAbbrs.nix-clean;
        };
      expected = {
        command = true;
        path = true;
        interval = [
          {
            Weekday = 7;
            Hour = 3;
            Minute = 15;
          }
        ];
        abbr = "nh clean all --keep 5 --keep-since 14d";
      };
    };
    "test the casks are exactly the declared apps" = {
      expr = lib.sort lib.lessThan (map (cask: cask.name) system.homebrew.casks);
      expected = [
        "1password"
        "capso"
        "claude"
        "codexbar"
        "firefox"
        "stremio"
      ];
    };
    "test the Dock pins the everyday apps" = {
      expr = map (app: app.tile-data.file-data._CFURLString) system.system.defaults.dock.persistent-apps;
      expected = [
        "/Users/nemestos/Applications/Home Manager Apps/Ghostty.app"
        "/Users/nemestos/Applications/Home Manager Apps/Zed.app"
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
    "test Claude Code is llm-agents.nix's" = {
      expr = home.programs.claude-code.package.drvPath == llmAgents.claude-code.drvPath;
      expected = true;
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
    "test Claude Code leaves out claude.ai's connectors, skills and plugins" = {
      expr = {
        connectors = home.home.sessionVariables.ENABLE_CLAUDEAI_MCP_SERVERS or null;
        skills = home.programs.claude-code.settings.syncClaudeAiSkills or null;
        plugins = home.programs.claude-code.settings.syncClaudeAiPlugins or null;
      };
      expected = {
        connectors = "false";
        skills = false;
        plugins = false;
      };
    };
    "test worktrees open the coding agent the agent's feature names, Claude Code here" = {
      expr = {
        inherit (home.fleet.codingAgent) command;
        inherit (home.programs.fish.shellAbbrs) wsc;
        wtab = lib.hasInfix "set -l cmd claude\n" home.programs.fish.functions.wtab.body;
        worktrunkHooks = home.programs.worktrunk.claudeCodeIntegration.enable;
      };
      expected = {
        command = "claude";
        wsc = "wt switch --create -x claude";
        wtab = true;
        worktrunkHooks = true;
      };
    };
    "test Claude Code's user-wide subagents: Explore, on Haiku" = {
      expr = lib.mapAttrs (
        _: text: lib.hasInfix "\nmodel: haiku\n" text
      ) home.programs.claude-code.agents;
      expected.Explore = true;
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
    "test Ghostty keeps the right Option key for typing characters such as ~" = {
      expr = home.programs.ghostty.settings.macos-option-as-alt;
      expected = [ "left" ];
    };
    "test fleet-verify checks what each feature promises" = {
      expr = lib.attrNames home.fleet.checks;
      expected = [
        "capso-agent-loaded"
        "capso-export-location"
        "claude-code-context"
        "claude-code-plugins"
        "claude-statusline-renders"
        "codexbar-agent-loaded"
        "codexbar-claude-source"
        "fish-login-shell"
        "fonts-hack-installed"
        "homebrew-casks-installed"
        "macos-dock-apps"
        "nix-clean-daemon-loaded"
        "omp-runs"
        "omp-settings"
      ];
    };
    "test Oh My Pi's settings: gruvbox, Nerd Font icons, GitHub, no update check, model roles" = {
      expr =
        let
          omp = lib.findFirst (p: lib.getName p == "omp") null home.home.packages;
        in
        {
          settings = omp.settings or null;
          activationWritesNothing = !(home.home.activation ? ompSettings);
        };
      expected = {
        settings = {
          theme = {
            dark = "dark-gruvbox";
            light = "light-gruvbox";
          };
          symbolPreset = "nerd";
          startup.checkUpdate = false;
          github.enabled = true;
          modelRoles = {
            default = "opencode-go/kimi-k3.1-pro:high";
            plan = "opencode-go/kimi-k3.1-pro:high";
            slow = "opencode-go/kimi-k3.1-pro:max";
            vision = "opencode-go/kimi-k3.1-pro";
            advisor = "opencode-go/deepseek-v4-pro:high";
            task = "opencode-go/deepseek-v4.1-flash";
            smol = "opencode-go/deepseek-v4.1-flash";
            commit = "opencode-go/deepseek-v4.1-flash";
            tiny = "opencode-go/deepseek-v4.1-flash";
            memory = "opencode-go/deepseek-v4.1-flash";
          };
          task = {
            maxEffort = "high";
            agentModelOverrides = {
              nix-check = "opencode-go/deepseek-v4.1-flash";
              nix-lookup = "opencode-go/deepseek-v4.1-flash";
            };
          };
          composer.predictions = false;
          compaction.thresholdTokens = 200000;
          retry.fallbackChains."opencode-go/kimi-k3.1-pro" = [ "opencode-go/deepseek-v4-pro" ];
        };
        activationWritesNothing = true;
      };
    };
    "test Oh My Pi is llm-agents.nix's, with nixd as its language server" = {
      expr = {
        llm-agents =
          (lib.findFirst (p: lib.getName p == "omp") null home.home.packages).unwrapped.drvPath or null
          == llmAgents.omp.drvPath;
        nixd = lib.hasSuffix "/bin/nixd" (
          (builtins.fromJSON (
            builtins.unsafeDiscardStringContext (home.home.file.".omp/agent/lsp.json".text or "{}")
          )).nixd.command or ""
        );
      };
      expected = {
        llm-agents = true;
        nixd = true;
      };
    };
    "test fleet-switch verifies the machine after activating" = {
      expr =
        let
          fleet-switch = lib.findFirst (p: lib.getName p == "fleet-switch") null home.home.packages;
        in
        lib.hasInfix "/bin/fleet-verify" fleet-switch.text;
      expected = true;
    };
    "test Capso starts at login, without the bundle id macOS ignores" = {
      expr = {
        inherit (home.launchd.agents.capso) enable;
        inherit (home.launchd.agents.capso.config) RunAtLoad;
        bundle = home.launchd.agents.capso.config.AssociatedBundleIdentifiers or null;
      };
      expected = {
        enable = true;
        RunAtLoad = true;
        bundle = null;
      };
    };
    "test CodexBar starts at login, without the bundle id macOS ignores" = {
      expr = {
        inherit (home.launchd.agents.codexbar) enable;
        inherit (home.launchd.agents.codexbar.config) RunAtLoad;
        bundle = home.launchd.agents.codexbar.config.AssociatedBundleIdentifiers or null;
      };
      expected = {
        enable = true;
        RunAtLoad = true;
        bundle = null;
      };
    };
    "test Claude Code's plugins are exactly the declared ones" = {
      expr = lib.attrNames home.programs.claude-code.plugins;
      expected = [
        "claude-md-management"
        "hookify"
        "nixd-lsp"
        "pr-review-toolkit"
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
    "test fleet's worktree hooks are user hooks, run without approval" = {
      expr = lib.mapAttrs (_: lib.attrNames) {
        inherit (home.programs.worktrunk.settings.projects."github.com/Nemestos/fleet")
          pre-start
          pre-merge
          ;
      };
      expected = {
        pre-start = [ "devshell" ];
        pre-merge = [ "check" ];
      };
    };
  };
}
