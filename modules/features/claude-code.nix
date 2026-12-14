{
  flake.modules.darwin.claude-code.nixpkgs.config.allowUnfreePackages = [ "claude-code" ];

  flake.modules.homeManager.claude-code.programs.claude-code = {
    enable = true;
    # Merged into the writable settings.json, so /config and /effort keep working.
    mutableSettings = true;
    settings = {
      theme = "dark-ansi"; # the terminal's palette: Ghostty's Gruvbox
      outputStyle = "Concise"; # built-in: results first, no preamble or narration
    };
  };
}
