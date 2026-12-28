{ config, lib, ... }:
let
  inherit (config.networking) domain hostName;
  fqdn = "pictures.${hostName}.${domain}";
in
{
  options.immich.enable = lib.mkEnableOption "Enable Immich";
  config = lib.mkIf config.immich.enable {
    services = {
      immich = {
        enable = true;
        port = 23456;
        accelerationDevices = [ "/dev/dri/renderD128" ];
        machine-learning.enable = false;
        host = "0.0.0.0";
        openFirewall = true;
        settings = {
          server = {
            externalDomain = "https://share.pictures.slothpi.duckdns.org";
          };
          newVersionCheck.enabled = false;
          oauth = {
            enabled = true;
            autoLaunch = true;
            autoRegister = true;
            clientId = "XC7uvVSwiqlJJqiAyG5Ud02jfnTkSF1v8B7ti3P9";
            clientSecret = "L1Gbe1oP5bBXBluLT5wa1tr9IBfriEwkMWbysvoFM9r5pf4ZXIZ3JJqu8Dlwz414aTIY8k56NzxhUtpAxxTWYmUyfw90awYWHL5X2Hso6p7Qe6ZB5aQ4FhTGK7ixOMu1";
            issuerUrl = "https://auth.slothpi.duckdns.org/application/o/immich/.well-known/openid-configuration";
            endSessionEndpoint = "https://auth.slothpi.duckdns.org/application/o/immich/end-session/";
            signingAlgorithm = "HS256";
          };
        };
      };
      immichframe = {
        enable = true;
        port = 64948;
        settings = {
          General = {
            ShowAlbumName = false;
            ShowTagsDesc = false;
            ShowPeopleDesc = false;
            ShowImageDesc = false;
            ImageZoom = false;
            ImagePan = false;
            ImageFill = false;
          };
          Accounts = [
            {
              ImmichServerUrl = "http://192.168.2.2:${toString config.services.immich.port}";
              ApiKey = "3rSeipERv8OZbEZMEZrD2iQDf6OjCnJI6dI01N9RZtA";
              Albums = [
                "16325e43-8054-49bd-b2ea-e08ef12c342f"
              ];
            }
          ];
        };
      };
      immich-public-proxy = {
        enable = true;
        immichUrl = "http://192.168.2.2:${toString config.services.immich.port}";
        openFirewall = true;
        port = 52344;
        settings = {
          allowDownload = 1;
          gallery = {
            singleImage = true;
          };
        };
      };
      nginx.virtualHosts."${fqdn}" = {
        # enableACME = true;
        useACMEHost = "${hostName}.${domain}";
        forceSSL = true;
        locations."/" = {
          proxyPass = "http://localhost:${toString config.services.immich.port}/";
          proxyWebsockets = true;
          recommendedProxySettings = true;
          extraConfig = ''
            client_max_body_size 50000M;
            proxy_read_timeout   600s;
            proxy_send_timeout   600s;
            send_timeout         600s;
          '';
        };
      };
      nginx.virtualHosts."share.pictures.slothpi.duckdns.org" = {
        useACMEHost = "${hostName}.${domain}";
        forceSSL = true;
        locations."/" = {
          proxyPass = "http://localhost:${toString config.services.immich-public-proxy.port}/";
          proxyWebsockets = true;
          recommendedProxySettings = true;
          extraConfig = ''
            client_max_body_size 50000M;
            proxy_read_timeout   600s;
            proxy_send_timeout   600s;
            send_timeout         600s;
          '';
        };
      };
    };

    users.users.immich.extraGroups = [ "video" "render" "users" ];

    hardware.graphics.enable = true;

    networking.firewall.allowedTCPPorts = [ config.services.immichframe.port ];

    systemd.services.immichframe.serviceConfig.ExecStart = lib.mkForce "${lib.getExe config.services.immichframe.package} --urls=http://[::]:${toString config.services.immichframe.port}";
  };
}
