{ den, ... }:
{
  den.users.nemestos = {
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
      den.aspects.theme
      den.aspects.zed
    ];
  };
}
