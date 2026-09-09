{ config, pkgs, lib, inputs, ... }:
{
  imports = [
    inputs.stylix.homeModules.stylix
  ];

  options.themes.enable = lib.mkEnableOption "Enable stylix";

  config = lib.mkIf config.themes.enable {
    stylix = {
      enable = true;
      base16Scheme = "${pkgs.base16-schemes}/share/themes/oxocarbon-dark.yaml";
      icons = {
        enable = true;
        package = pkgs.papirus-icon-theme;
        light = "Papirus-Light";
        dark = "Papirus-Dark";
      };
      fonts = {
        sansSerif = {
          package = pkgs.powerline-fonts;
          name = "Source Code Pro for Powerline";
        };
        serif = config.stylix.fonts.sansSerif;
        monospace = config.stylix.fonts.sansSerif;
        sizes = {
          desktop = 14;
          applications = 12;
          terminal = 12.0;
          popups = config.stylix.fonts.sizes.desktop;
        };
      };
      targets = {
        hyprlock.enable = false;
        firefox.profileNames = [ "default" "unlocked" ];
        zen-browser.profileNames = [ "default" "unlocked" ];
      };
    };
  };
}
