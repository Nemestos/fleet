{ den, ... }:
{
  den.aspects.git = {
    includes = [ den.aspects.ssh ];

    homeManager =
      { config, user, ... }:
      {
        programs.fish.shellAbbrs = {
          g = "git";
          ga = "git add";
          gap = "git add --patch";
          gb = "git branch";
          gc = "git commit";
          gcm = {
            expansion = "git commit -m '%'";
            setCursor = true;
          };
          gd = "git diff";
          gds = "git diff --staged";
          gl = "git log --oneline --graph --decorate";
          gp = "git push";
          gpl = "git pull";
          gs = "git status --short --branch";
          gsw = "git switch";
          gswc = "git switch --create";
        };

        programs.git = {
          enable = true;
          signing = {
            format = "ssh";
            key = config.sops.secrets.ssh-private-key.path;
            signByDefault = true;
            allowedSigners = "${user.email} ${user.sshPublicKey}";
          };
          settings = {
            user = {
              name = user.pseudo;
              inherit (user) email;
            };
            init.defaultBranch = "main";
            push.autoSetupRemote = true;
          };
        };
      };
  };
}
