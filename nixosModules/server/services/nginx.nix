{ config, lib, ... }:
let
  inherit (config.networking) domain hostName;
in
{
  options.nginx.enable = lib.mkEnableOption "Enable nginx";
  config = lib.mkIf config.nginx.enable {
    age.secrets = {
      duckdns = {
        file = ../secrets/duckdns.age;
        mode = "400";
        owner = "acme";
        group = "acme";
      };
    };

    users.users.nginx.extraGroups = [ "acme" ];

    networking.firewall = {
      allowedTCPPorts = [ 80 443 ];
      allowedUDPPorts = [ 80 443 ];
    };

    security.acme = {
      defaults = {
        email = "cyrus.ng@protonmail.com";
        credentialFiles = {
          "DUCKDNS_TOKEN_FILE" = config.age.secrets.duckdns.path;
        };
        dnsProvider = "duckdns";
      };
      acceptTerms = true;
      certs = {
        "${hostName}.${domain}" = { 
          dnsProvider = "duckdns";
          extraDomainNames = [
            "*.${hostName}.${domain}"
            "*.pictures.${hostName}.${domain}"
          ];
        };
      };
    };

    services.nginx = {
      enable = true;
      recommendedProxySettings = true;
      recommendedTlsSettings = true;
      recommendedGzipSettings = true;
      recommendedOptimisation = true;
      checkConfig.skips = [
        # all headers are redefined in full, no option to define inherit
        # behavior for proxy_set_header exists
        "proxy_set_header_redefinition"
        "default_server_flag"
        "try_files_is_evil_too"
        "proxy_buffering_off"
        "ssl_ecdh_curve"
      ];
    };
  };
}




