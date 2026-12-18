{ config, lib, ... }:
let
  # `omp config get` takes a dotted key; the files nest them. It refuses a key inside a record.
  records = [
    "modelRoles"
    "retry.fallbackChains"
  ];
  leaves =
    let
      go =
        path: value:
        let
          key = lib.concatStringsSep "." path;
        in
        if lib.isAttrs value && !(lib.elem key records) then
          lib.concatLists (lib.mapAttrsToList (name: go (path ++ [ name ])) value)
        else
          [ { inherit key value; } ];
    in
    go [ ];

  inherit (config.flake.meta.opencodeGo.models) strong cheap;

  themes.gruvbox = {
    dark = "dark-gruvbox";
    light = "light-gruvbox";
  };
  settingsFor = style: {
    modelRoles = {
      # Without a level, omp 19.7 starts it at `max` (as `slow`, the same model), not at defaultThinkingLevel.
      default = "${strong}:high";
      plan = "${strong}:high";
      slow = "${strong}:max";
      vision = strong;
      advisor = "opencode-go/deepseek-v4-pro:high";
      task = cheap;
      smol = cheap;
      commit = cheap;
      tiny = cheap;
      memory = cheap;
    };
    task = {
      # `max` stays for the `slow` role in the main session: in a subagent it multiplies the cost.
      maxEffort = "high";
    };
    # Predicting the next message is one more request on the active model per turn.
    composer.predictions = false;
    # Each request rereads the whole context: unset, omp compacts near Kimi's 1M tokens.
    compaction.thresholdTokens = 200000;
    # For an outage or a rate limit: the Go allowance is shared, so no fallback outlasts it.
    retry.fallbackChains.${strong} = [ "opencode-go/deepseek-v4-pro" ];
    theme = themes.${style.theme};
    symbolPreset = "nerd";
    # Nix provides omp (llm-agents.nix): updates come through flake.lock, not omp.
    startup.checkUpdate = false;
    github.enabled = true;
  };
in
{
  flake.modules.darwin.omp =
    { config, ... }:
    {
      sops.secrets.opencode-api-key.owner = config.system.primaryUser;
    };

  flake.modules.homeManager.omp =
    {
      config,
      llmAgents,
      osConfig,
      pkgs,
      ...
    }:
    let
      package = llmAgents.omp;
      settings = settingsFor config.fleet.style;
      # Read at each start, not stored: a rotated secret needs no rebuild.
      key = osConfig.sops.secrets.opencode-api-key.path;
      # An overlay above ~/.omp/agent/config.yml, which omp keeps for /settings and sign-ins:
      # /settings cannot change these keys. JSON is YAML.
      omp = pkgs.symlinkJoin {
        name = "omp-${package.version}";
        paths = [ package ];
        nativeBuildInputs = [ pkgs.makeWrapper ];
        postBuild = ''
          wrapProgram $out/bin/omp --prefix PI_CONFIG_FILES : ${pkgs.writeText "omp-settings.json" (builtins.toJSON settings)} \
            --run 'export OPENCODE_API_KEY="$(<${key})"'
        '';
        inherit (package) meta;
      };
    in
    {
      fleet.codingAgent.command = lib.mkDefault "omp";

      home.packages = [ omp ];

      home.file = {
        # omp finds nixd only on PATH: an override of its built-in server, not a new one.
        ".omp/agent/lsp.json".text = builtins.toJSON {
          nixd.command = lib.getExe pkgs.nixd;
        };
        # Its state and session for herdr, which reads no omp screen.
        ".omp/agent/extensions/herdr-omp-agent-state.ts" = lib.mkIf config.programs.herdr.enable {
          source = "${config.fleet.herdr.integration "omp"}/.omp/agent/extensions/herdr-omp-agent-state.ts";
        };
      }
      # omp reads ~/.claude/skills only as a project's, from a directory under $HOME outside a repo.
      // lib.mapAttrs' (
        name: source:
        lib.nameValuePair ".omp/agent/skills/${name}" {
          inherit source;
          recursive = true;
        }
      ) config.fleet.codingAgent.skills;

      # native:user: from $HOME, omp also lists ~/.claude/skills, as claude:project.
      fleet.checks.omp-skills = ''
        found=$(cd "$HOME" && ${lib.getExe omp} skill list --json \
          | ${lib.getExe pkgs.jq} -r '.skills[] | select(.source == "native:user") | .name')
      ''
      + lib.concatMapStrings (name: ''
        if ! grep -qx ${name} <<<"$found"; then
          echo "omp does not list the skill ${name} from ~/.omp/agent/skills"
          exit 1
        fi
      '') (lib.attrNames config.fleet.codingAgent.skills);

      # A key stored by `/login` wins over the environment.
      fleet.checks.omp-opencode-key = ''
        if [ "$(${lib.getExe omp} token opencode-go)" != "$(cat ${key})" ]; then
          echo "omp's OpenCode Go key is not the secret's: /logout opencode-go in omp"
          exit 1
        fi
      '';

      fleet.checks.omp-herdr-integration = lib.mkIf config.programs.herdr.enable ''
        if ! herdr integration status | grep -q '^omp: current'; then
          herdr integration status | grep '^omp:'
          exit 1
        fi
      '';

      fleet.checks.omp-runs = ''
        ${lib.getExe omp} --version >/dev/null
      '';

      # A key config.yml also sets would hide whether the value read back comes from the overlay.
      fleet.checks.omp-settings = lib.concatMapStrings (leaf: ''
        if ${lib.getExe omp} config list --scope global --json \
          | ${lib.getExe pkgs.jq} -e 'has("${leaf.key}")' >/dev/null; then
          echo "omp ${leaf.key} is also set in config.yml: omp config reset ${leaf.key}"
          exit 1
        fi
        # -S: omp keeps a record's key order, builtins.toJSON sorts it.
        actual=$(${lib.getExe omp} config get ${leaf.key} --json | ${lib.getExe pkgs.jq} -cS .value)
        if [ "$actual" != ${lib.escapeShellArg (builtins.toJSON leaf.value)} ]; then
          echo "omp ${leaf.key} is $actual"
          exit 1
        fi
      '') (leaves settings);
    };

  flake.tests.omp = {
    "test each setting is read back by its dotted key" = {
      expr = leaves {
        theme.dark = "dark-gruvbox";
        github.enabled = true;
        disabledProviders = [ "ollama" ];
        modelRoles.smol = "opencode-go/deepseek-v4.1-flash";
        retry.fallbackChains."a/b" = [ "c" ];
        task.maxEffort = "high";
      };
      expected = [
        {
          key = "disabledProviders";
          value = [ "ollama" ];
        }
        {
          key = "github.enabled";
          value = true;
        }
        {
          key = "modelRoles";
          value.smol = "opencode-go/deepseek-v4.1-flash";
        }
        {
          key = "retry.fallbackChains";
          value."a/b" = [ "c" ];
        }
        {
          key = "task.maxEffort";
          value = "high";
        }
        {
          key = "theme.dark";
          value = "dark-gruvbox";
        }
      ];
    };
  };
}
