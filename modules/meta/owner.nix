# The owner of the fleet, defined once. Modules read it from the flake-parts config
# (`config.flake.meta.owner`) instead of passing it through `specialArgs`.
{
  flake.meta.owner = {
    username = "nemestos";
    uid = 501; # `id -u`: must match the existing account
    name = "Léo Turpin";
    email = "perso@leoturpin.fr";
  };
}
