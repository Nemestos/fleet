{
  den.aspects.firefox.sync.homeManager.programs.firefox.profiles.default.settings = {
    # Default from Firefox 163: remove it then. Before that, the account's choices
    # win, and changing them deletes data for every device.
    "services.sync.perDeviceEngineChoices" = true;
    "services.sync.engine.addons" = false;
    "services.sync.engine.addresses" = false;
    "services.sync.engine.creditcards" = false;
    "services.sync.engine.passwords" = false;
    "services.sync.engine.prefs" = false;
  };
}
