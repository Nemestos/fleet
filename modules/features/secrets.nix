{ config, inputs, ... }:
let
  inherit (config.flake.meta) owner;
in
{
  flake.modules.darwin.secrets =
    { config, ... }:
    {
      # Darwin's module, not home-manager's: that one decrypts in a login agent, after activation.
      imports = [ inputs.sops-nix.darwinModules.sops ];
      sops = {
        defaultSopsFile = ../../secrets/secrets.yaml;
        # Where `sops` looks on macOS: one key edits and decrypts.
        age.keyFile = "${
          config.users.users.${owner.username}.home
        }/Library/Application Support/sops/age/keys.txt";
      };
    };

  flake.modules.homeManager.secrets =
    {
      lib,
      osConfig,
      pkgs,
      ...
    }:
    {
      home.packages = [ pkgs.sops ];

      fleet.checks.secrets-decrypted = lib.concatMapStrings (secret: ''
        if [ ! -s ${secret.path} ]; then
          echo "${secret.name} is not decrypted at ${secret.path}"
          exit 1
        fi
      '') (lib.attrValues osConfig.sops.secrets);
    };
}
