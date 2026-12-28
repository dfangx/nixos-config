{ config, lib, ... }:
let
  inherit (config.networking) domain hostName;
  fqdn = "search.${hostName}.${domain}";
in
{
  options.searx.enable = lib.mkEnableOption "Enable searxng";
  config = lib.mkIf config.searx.enable {
    age.secrets.searx.file = ../secrets/searx.age;
    services = {
      searx = {
        enable = true;
        redisCreateLocally = true;
        runInUwsgi = true;
        uwsgiConfig = {
          socket = "/run/searx/searx.sock";
          http = ":8888";
          chmod-socket = "660";
        };
        # Server configuration
        server = {
          base_url = "https://${fqdn}";
          port = 8888;
          bind_address = "127.0.0.1";
          secret_key = config.age.secrets.searx.path;
          limiter = true;
          public_instance = true;
          image_proxy = true;
          method = "GET";
        };
      };
      nginx.virtualHosts."${fqdn}" = {
        useACMEHost = "${hostName}.${domain}";
        forceSSL = true;
        locations."/" = {
          # proxyPass = "http://localhost:${toString config.services.immich.port}/";
          # proxyWebsockets = true;
          recommendedProxySettings = true;
          extraConfig = ''
            uwsgi_pass unix:${config.services.searx.uwsgiConfig.socket};
            client_max_body_size 50000M;
            proxy_read_timeout   600s;
            proxy_send_timeout   600s;
            send_timeout         600s;
          '';
        };
      };
    };
  };
}
