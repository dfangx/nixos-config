{ inputs, config, pkgs, lib, ... }:
{
  imports = [
    inputs.zen-browser.homeModules.beta
  ];
  options.zen-browser.enable = lib.mkEnableOption "Enable Zen Browser";
  config = lib.mkIf config.zen-browser.enable {
    # home = {
    #   packages = with pkgs; [
    #     tridactyl-native
    #     pywalfox-native
    #   ];
    # };

    programs.zen-browser = {
      enable = true;
      setAsDefaultBrowser = true;
      nativeMessagingHosts = with pkgs; [
        tridactyl-native
      ];
      policies = {
        AutofillAddressEnabled = true;
        AutofillCreditCardEnabled = false;
        DisableAppUpdate = true;
        DisableFeedbackCommands = true;
        DisableFirefoxStudies = true;
        DisablePocket = true;
        DisableTelemetry = true;
        DontCheckDefaultBrowser = true;
        NoDefaultBookmarks = true;
        OfferToSaveLogins = false;
        EnableTrackingProtection = {
          Value = true;
          Locked = true;
          Cryptomining = true;
          Fingerprinting = true;
        };
        Preferences = {
          "browser.link.open_newwindow" = 3;
        };
      };
      profiles = {
        default = {
          sine = {
            enable = true;
          };
          extensions.packages = with pkgs.nur.repos.rycee.firefox-addons; [
            tridactyl
            facebook-container
            multi-account-containers
            enhanced-github
            enhancer-for-youtube
            old-reddit-redirect
            reddit-enhancement-suite
            ublock-origin
            bitwarden
            sponsorblock
          ];
          isDefault = true;
          id = 0;
          search = {
            default = "ddg";
            force = true;
            engines = {
              "searXNG" = {
                urls = [
                  {
                    template = "https://search.slothpi.duckdns.org/search";
                    params = [
                      { name = "q"; value = "{searchTerms}"; }
                    ];
                  }
                ];
                definedAlias = [ "@sx" ];
              };
            };
          };
        };
        unlocked = {
          isDefault = false;
          id = 1;
        };
      };
    };

    # home.file.".mozilla/native-messaging-hosts/tridactyl.json".source = "${pkgs.tridactyl-native}/lib/mozilla/native-messaging-hosts/tridactyl.json";
  };
}

