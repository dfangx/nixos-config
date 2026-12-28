{ config, lib, pkgs, pkgsStable, ... }:
let
  inherit (config.networking) domain hostName;
  fqdn = "vpn.${hostName}.${domain}";
in
{
  options.wireguard.enable = lib.mkEnableOption "Enable wireguard";
  config = lib.mkIf config.wireguard.enable {
    age.secrets = {
      wireguard = {
        file = ../secrets/wireguard.age;
        mode = "400";
      };

      # oneplus 8T
      wgPskPeer0 = {
        file = ../secrets/wgPskPeer0.age;
        mode = "400";
      };

      # Asus Zenbook
      wgPskPeer1 = {
        file = ../secrets/wgPskPeer1.age;
        mode = "400";
      };

      # Rachel iPhone
      wgPskPeer2 = {
        file = ../secrets/wgPskPeer2.age;
        mode = "400";
      };

      # Thinkpad X1 Yoga
      wgPskPeer3 = {
        file = ../secrets/wgPskPeer3.age;
        mode = "400";
      };

      # regulus
      wgPskPeer4 = {
        file = ../secrets/wgPskPeer4.age;
        mode = "400";
      };
    };

    services = {
      # wg-access-server = {
      #   enable = false;
      #   # pkgs.wg-access-server.overrideAttrs ( oldAttrs: { 
      #   #   ui = pkgs.buildNpmPackage.override { nodejs = pkgs.nodejs_22; } rec {
      #   #     version = "0.12.1";

      #   #     src = pkgs.fetchFromGitHub {
      #   #       owner = "freifunkMUC";
      #   #       repo = "wg-access-server";
      #   #       rev = "v${version}";
      #   #       hash = "sha256-AhFqEmHrx9MCdjnB/YA3qU7KsaMyLO+vo53VWUrcL8I=";
      #   #     };
      # 
      #   #     pname = "wg-access-server-ui";

      #   #     npmDepsHash = "sha256-04AkSDSKsr20Jbx5BJy36f8kWNlzzplu/xnoDTkU8OQ=";

      #   #     sourceRoot = "${src.name}/website";

      #   #     installPhase = ''
      #   #       mv build $out
      #   #     '';
      #   #   };
      #   # });
      #   secretsFile = config.age.secrets.wireguard.path;
      #   settings = {
      #     dns.enabled = false;
      #     httpHost = "127.0.0.1";
      #     externalHost = fqdn;
      #     port = 8000;
      #     wireguard.port = 49283;
      #     auth.oidc = {
      #       name = "Authentik";
      #       issuer = "https://auth.slothpi.duckdns.org/application/o/wireguard/";
      #       redirectURL = "https://vpn.slothpi.duckdns.org/callback";
      #       clientID = "DLSe0D2zWq8Ws0CowlMVSapWWikTFXJMM8acpHc2";
      #       scopes = [
      #         "openid"
      #         "profile"
      #       ];
      #       claimMapping.admin = "'authentik Admins' in groups";
      #     };
      #   };
      # };

      nginx = {
        virtualHosts."${fqdn}" = {
          useACMEHost = "${hostName}.${domain}";
          forceSSL = true;
          locations = {
            "/" = {
              proxyPass = "http://${config.virtualisation.oci-containers.containers.wgPortal.environment.WG_PORTAL_WEB_LISTENING_ADDRESS}/";
            };
          };
        };
      };
    };

    networking = {
      nat = {
        enable = true;
        enableIPv6 = true;
        externalInterface = "end0";
        internalInterfaces = [ "wg0" ];
      };
      wireguard = {
        enable = true;
        interfaces.wg0 = {
          ips = [ "10.44.0.1/32" "fd48:4c4:7aa9::1/128" ];
          mtu = 1420;
          listenPort = 49283;
          privateKeyFile = config.age.secrets.wireguard.path;
          postSetup = ''
            ${pkgs.iptables}/bin/iptables -A FORWARD -i wg0 -j ACCEPT
            ${pkgs.iptables}/bin/iptables -t nat -A POSTROUTING -s 10.44.0.1/32 -o end0 -j MASQUERADE
            ${pkgs.iptables}/bin/ip6tables -A FORWARD -i wg0 -j ACCEPT
            ${pkgs.iptables}/bin/ip6tables -t nat -A POSTROUTING -s fd48:4c4:7aa9::1/128 -o end0 -j MASQUERADE
          '';
          postShutdown = ''
            ${pkgs.iptables}/bin/iptables -D FORWARD -i wg0 -j ACCEPT
            ${pkgs.iptables}/bin/iptables -t nat -D POSTROUTING -s 10.44.0.1/32 -o end0 -j MASQUERADE
            ${pkgs.iptables}/bin/ip6tables -D FORWARD -i wg0 -j ACCEPT
            ${pkgs.iptables}/bin/ip6tables -t nat -D POSTROUTING -s fd48:4c4:7aa9::1/128 -o end0 -j MASQUERADE
          '';
        };
      };
      firewall = {
        allowedUDPPorts = [ config.networking.wireguard.interfaces.wg0.listenPort ];
      };
    };

    virtualisation.oci-containers.containers.wgPortal = let
      yamlFormat = pkgs.formats.yaml {};
      wgPortalSettings = {
        auth = {
          oauth = [
            {
              provider_name = "authentik";
              display_name = "Log in with Authentik";
              registration_enabled = true;
              client_id = "DLSe0D2zWq8Ws0CowlMVSapWWikTFXJMM8acpHc2";
              client_secret = "xqhgDuMDaPrc2MRkBAw30vUiNMpU6Ln6sX6oL2DSckhqyPBLbPmapxwWLZBrj22j3MJ3ITHyhnfpinxC4xwr8Q5ceCqt3UvnLhrf4skkmFEhxigx5KZDShCgp9iHFBfh";
              auth_url = "https://auth.slothpi.duckdns.org/application/o/authorize/";
              token_url = "https://auth.slothpi.duckdns.org/application/o/token/";
              user_info_url = "https://auth.slothpi.duckdns.org/application/o/userinfo/";
              extra_scopes = [
                "openid"
                "profile"
                "email"
                "is_admin"
              ];
              field_map = {
                email = "email";
                user_identifier = "email";
                is_admin = "is_admin";
              };
            }
          ];
        };
      };
      wgPortalConfig = yamlFormat.generate "wg-portal.yaml" wgPortalSettings;
    in
    {
      image = "ghcr.io/h44z/wg-portal:v2";
      capabilities ={
        NET_ADMIN = true;
      };
      extraOptions = [
        "--network=host"
      ];
      autoStart = true;
      volumes = [
        "/var/lib/wg-portal/data:/app/data"
        "/var/lib/wg-portal/config:/app/config"
        "${wgPortalConfig}:/app/config/config.yaml:ro"
      ];
      environment = {
        WG_PORTAL_CORE_EDITABLE_KEYS = "true";
        WG_PORTAL_CORE_SELF_PROVISIONING_ALLOWED = "false";
        WG_PORTAL_CORE_IMPORT_EXISTING = "true";
        WG_PORTAL_CORE_RESTORE_STATE = "true";
        WG_PORTAL_ADVANCED_LOG_LEVEL = "debug";
        WG_PORTAL_WEB_LISTENING_ADDRESS = "127.0.0.1:43287";
        WG_PORTAL_WEB_EXTERNAL_URL = "https://${fqdn}";
        WG_PORTAL_AUTH_WEBAUTHN_ENABLED = "false";
        WG_PORTAL_CORE_DISABLE_ADMIN_USER = "true";
      };
    };

    systemd.tmpfiles.rules = [
      "d /var/lib/wg-portal 0750 root root -"
      "d /var/lib/wg-portal/data 0750 root root -"
      "d /var/lib/wg-portal/config 0750 root root -"
    ];
  };
}
