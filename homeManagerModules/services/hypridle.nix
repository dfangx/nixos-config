{ config, pkgs, lib, ... }:
{
  options.hypridle.enable = lib.mkEnableOption "Enable hypridle";
  config = lib.mkIf config.hypridle.enable {
    services.hypridle = let
      uwsmLauncher = "${lib.getExe pkgs.uwsm} app --";
      hyprctl = "${lib.getExe' pkgs.hyprland "hyprctl"}";
      hyprlock = "${uwsmLauncher} ${lib.getExe config.programs.hyprlock.package}";
      loginctl = "${lib.getExe' pkgs.systemd "loginctl"}";
      killall = "${lib.getExe pkgs.killall}";
    in
    {
      enable = true;
      settings = {
        general = {
          lock_cmd = "pidof hyprlock || ${hyprlock} -q --grace 0";
          ignore_dbus_inhibit = false;
          before_sleep_cmd = "${loginctl} lock-session"; 
          after_sleep_cmd = "${hyprctl} dispatch (hl.dsp.dpms({action='on'}))";
        };
        listener = [
          { 
            timeout = 600;  
            on-timeout = "pidof hyprlock || ${hyprlock} -q --grace 0}"; 
          } 
          { 
            timeout = 900;  
            on-timeout = "${hyprctl} dispatch (hl.dsp.dpms({action='off'}))";
            on-resume = "${hyprctl} dispatch (hl.dsp.dpms({action='on'}))";
          } 
          { 
            timeout = 1200; 
            on-timeout = "${pkgs.systemd}/bin/systemctl suspend";
          } 
        ];
      };
    };
    systemd.user.services.hypridle.Unit.After = lib.mkForce "graphical-session.target";
  };
}
