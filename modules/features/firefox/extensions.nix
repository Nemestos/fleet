{
  den.aspects.firefox.extensions.homeManager =
    let
      forceInstalled = slug: {
        default_area = "navbar";
        installation_mode = "force_installed";
        install_url = "https://addons.mozilla.org/firefox/downloads/latest/${slug}/latest.xpi";
      };
    in
    {
      programs.firefox.policies = {
        ExtensionSettings = {
          "{d634138d-c276-4fc8-924b-40a0ea21d284}" = forceInstalled "1password-x-password-manager";
          "uBlock0@raymondhill.net" = forceInstalled "ublock-origin";
        };

        # 1Password fills these in.
        AutofillAddressEnabled = false;
        AutofillCreditCardEnabled = false;
        PasswordManagerEnabled = false;
      };
    };
}
