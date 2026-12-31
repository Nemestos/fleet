{ inputs, ... }:
{
  flake-file.inputs.sops-nix = {
    url = "github:Mic92/sops-nix";
    inputs.nixpkgs.follows = "nixpkgs";
  };

  den.aspects.secrets = {
    homeManager =
      { config, user, ... }:
      let
        # Not declarative: restore it by hand on a new machine.
        ageKeyFile = "${config.xdg.configHome}/sops/age/keys.txt";
      in
      {
        imports = [ inputs.sops-nix.homeManagerModules.sops ];

        sops = {
          defaultSopsFile = ../../secrets/${user.userName}.yaml;
          age.keyFile = ageKeyFile;
        };

        home.sessionVariables.SOPS_AGE_KEY_FILE = ageKeyFile;
      };

    provides.to-hosts.nixos =
      { config, user, ... }:
      {
        imports = [ inputs.sops-nix.nixosModules.sops ];

        sops = {
          inherit (config.home-manager.users.${user.userName}.sops) defaultSopsFile;
          age = { inherit (config.home-manager.users.${user.userName}.sops.age) keyFile; };
        };
      };
  };
}
