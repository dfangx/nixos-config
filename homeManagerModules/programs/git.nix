{ config, lib, ... }:
{
  options.git.enable = lib.mkEnableOption "Enable git";
  config = lib.mkIf config.git.enable {
    programs.git = {
      enable = true;
      settings.user.name = "dfangx";
      settings.user.email = "github.oxfrj2ct@bged98.anonaddy.com";
    };
  };
}
