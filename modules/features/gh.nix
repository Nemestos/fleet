# GitHub CLI. Git goes through SSH (1Password's agent); gh's token is kept in the macOS keychain.
{
  flake.modules.homeManager.gh.programs.gh = {
    enable = true;
    settings.git_protocol = "ssh";
    gitCredentialHelper.enable = false; # SSH, not HTTPS
  };
}
