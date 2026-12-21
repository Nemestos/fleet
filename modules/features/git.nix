{
  den.aspects.git.homeManager =
    { user, ... }:
    {
      programs.git = {
        enable = true;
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
}
