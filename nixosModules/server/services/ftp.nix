{ config, lib, ... }:
{
  options.ftp.enable = lib.mkEnableOption "Enable ftp server";
  config = lib.mkIf config.ftp.enable {
    networking = {
      firewall = {
        allowedTCPPorts = [ 20 21 34566 ];
      };
    };
    security.pam.services.vsftpd.enable = true;
    services.vsftpd = {
      enable = true;
      localUsers = true;
      userlistEnable = true;
      userlist = [ "ftpuser" ];
      writeEnable = true;
      localRoot = "/srv/ftp/doorbell";
      extraConfig = ''
        pasv_min_port=34566 
        pasv_max_port=34566 
      '';
    };
    users.users = {
      ftpuser = {
        isSystemUser = true;
        hashedPassword = "$y$j9T$XgXobCeRJMzoHs79Qh/wN1$d/PKmABq92qsGEkNUv7oC9.zgr.SxvgmIkIgkS7nXE7";
        group = "ftpgroup";
      };
    };
    users.groups.ftpgroup.name = "ftpgroup";
  };
}
