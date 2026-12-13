# Firefox (Homebrew cask: Mozilla's signed build, which updates itself) with extensions
# force-installed through enterprise policies, written by home-manager to macOS defaults.
# The profile is untouched: Firefox Sync keeps working. Check `about:policies` after a switch.
{ config, lib, ... }:
let
  # Extension ID → addons.mozilla.org slug.
  extensions = {
    "uBlock0@raymondhill.net" = "ublock-origin";
    "{d634138d-c276-4fc8-924b-40a0ea21d284}" = "1password-x-password-manager";
  };
in
{
  flake.modules.homeManager.firefox.programs.firefox = {
    enable = true;
    package = null; # installed by the cask
    policies.ExtensionSettings = lib.mapAttrs (_: slug: {
      installation_mode = "force_installed";
      install_url = "https://addons.mozilla.org/firefox/downloads/latest/${slug}/latest.xpi";
      default_area = "navbar"; # pinned to the toolbar, not hidden in the extensions menu
    }) extensions;
  };

  flake.modules.darwin.firefox = {
    homebrew = {
      enable = true;
      casks = [ "firefox" ];
    };
    home-manager.sharedModules = [ config.flake.modules.homeManager.firefox ];
  };
}
