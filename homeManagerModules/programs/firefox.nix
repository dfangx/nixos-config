{ config, pkgs, lib, ... }:
{
  options.firefox.enable = lib.mkEnableOption "Enable firefox";
  config = lib.mkIf config.firefox.enable {
    # home = {
    #    sessionVariables.BROWSER = "${lib.getExe' config.programs.firefox.package "firefox"}";
    # };

    xdg.mimeApps.associations.added = {
      "x-scheme-handler/mpv" = [ "open-in-mpv.desktop" ];
    };

    programs.firefox = {
      enable = true;
      package = pkgs.firefox;
      configPath = "${config.xdg.configHome}/mozilla/firefox";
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
      };
      profiles = {
        default = {
          extensions.packages = with pkgs.nur.repos.rycee.firefox-addons; [
            tridactyl
            facebook-container
            multi-account-containers
            enhanced-github
            # enhancer-for-youtube
            old-reddit-redirect
            reddit-enhancement-suite
            ublock-origin
            sponsorblock
            bitwarden
          ];
          isDefault = true;
          id = 0;
          search = {
            default = "ddg";
          };
        };
        unlocked = {
          isDefault = false;
          id = 1;
        };
      };
    };
  };
}
