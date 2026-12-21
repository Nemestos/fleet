{ den, ... }:
{
  den.users.nemestos = {
    firstName = "Léo";
    lastName = "Turpin";
    pseudo = "nemestos";
    email = "perso@leoturpin.fr";
  };

  den.aspects.nemestos = {
    includes = [
      den.batteries.primary-user
      den.aspects.claude-code
      den.aspects.fish
      den.aspects.ghostty
      den.aspects.git
    ];

    homeManager.home.sessionPath = [ "$HOME/.local/bin" ];
  };
}
