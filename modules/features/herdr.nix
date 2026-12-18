# herdr: a terminal multiplexer for coding agents.
{
  flake.modules.homeManager.herdr = {
    programs.herdr.enable = true;

    fleet.checks.herdr-runs = ''
      herdr --version >/dev/null
    '';
  };
}
