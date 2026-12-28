{ config, lib, ... }:
let
  inherit (config.networking) domain hostName;
  fqdn = "notes.${hostName}.${domain}";
in
{
  options.trilium.enable = lib.mkEnableOption "Enable Trilium";
  config = lib.mkIf config.trilium.enable {
    services = {
      trilium-server = {
        enable = true;
        instanceName = "SlothNotes";
        port = 52634;
        nginx = {
          enable = true;
          forceSSL = true;
          enableACME = true;
          hostName = fqdn;
        }
      };
    };
  };
}
