{ lib, ... }:
let
  inherit (lib) mkOption types;
in
{
  options.flake.meta.opencodeGo.models = {
    strong = mkOption {
      type = types.str;
      description = "The OpenCode Go model for the main work (`opencode-go/<id>`).";
    };
    cheap = mkOption {
      type = types.str;
      description = "The OpenCode Go model for small tasks: titles, commits, subagents.";
    };
  };

  # Kimi K3.1 Pro has the best open-model score and a $60 Go limit;
  # DeepSeek V4.1 Flash ties GLM-5.3 at ~16x its requests per 5 h.
  config.flake.meta.opencodeGo.models = {
    strong = "opencode-go/kimi-k3.1-pro";
    cheap = "opencode-go/deepseek-v4.1-flash";
  };
}
