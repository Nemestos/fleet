# What every macOS host has.
{
  flake.modules.darwin.base = {
    time.timeZone = "Europe/Paris";
    # Loads the Nix environment in login shells.
    programs.zsh.enable = true;
  };
}
