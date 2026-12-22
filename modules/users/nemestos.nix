{ den, ... }:
{
  den.users.nemestos = {
    pseudo = "nemestos";
    email = "perso@leoturpin.fr";
    locale = "fr_FR";
    sshPublicKey = "ssh-ed25519 AAAAC3NzaC1lZDI1NTE5AAAAIKMUAxFVDm2Hc6tIev/dcOZBgM0HwIvVNlP5SN+G9nFS nemestos";
  };

  den.aspects.nemestos = {
    includes = [
      den.batteries.primary-user
      den.aspects.claude-code
      den.aspects.firefox
      den.aspects.firefox-home-page
      den.aspects.fish
      den.aspects.ghostty
      den.aspects.git
      den.aspects.ssh
      den.aspects.theme
      den.aspects.zed
    ];
  };
}
