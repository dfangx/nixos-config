{ config, lib, ... }:
{
  options.hyprpaper.enable = lib.mkEnableOption "Enable hyprpaper";
  config = lib.mkIf config.hyprpaper.enable {
    services.hyprpaper = {
      enable = true;
      settings = {
        ipc = true;
        splash = false;
        # preload = [
        #   "${config.xdg.userDirs.pictures}/wallpapers/20180616_100824.jpg"
        #   "${config.xdg.userDirs.pictures}/wallpapers/IMG_20221011_131105.jpg"
        # ];
        wallpaper = [
          {
            monitor = "";
            path = "${config.xdg.userDirs.pictures}/wallpapers/_Z729338-2.jpg";
            fit_mode = "cover";
          }
        ];
      };
    };
    systemd.user.services.hyprpaper.Unit.After = lib.mkForce "graphical-session.target";
  };
}
