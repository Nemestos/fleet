{ den, ... }:
{
  den.users.nemestos = {
    pseudo = "nemestos";
    email = "perso@leoturpin.fr";
    locale = "fr_FR";
    timeZone = "Europe/Paris";
    keyboardLayout = "fr";
    sshPublicKey = "ssh-ed25519 AAAAC3NzaC1lZDI1NTE5AAAAIKMUAxFVDm2Hc6tIev/dcOZBgM0HwIvVNlP5SN+G9nFS nemestos";
    kdriveId = "2355046";
  };

  den.aspects.nemestos = {
    includes = [
      den.batteries.primary-user
      den.aspects.claude-code._
      den.aspects.direnv
      den.aspects.fish
      den.aspects.git
      den.aspects.locale
      den.aspects.nix-shortcuts
      den.aspects.opencode
      den.aspects.ssh
      den.aspects.theme
    ];
  };
}
