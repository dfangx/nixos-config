{ pkgs, inputs, lib, ... }:
{
  imports = [
    ./common.nix
  ];

  desktop.enable = true;
  firefox.enable = false;
  zen-browser.enable = true;

  home = {
    packages = let
      qS = inputs.quickshell.packages.x86_64-linux.default.override {
        withX11 = false;
      };
    in
    with pkgs; [
      heroic
      protonup-qt
      wineWow64Packages.waylandFull
      thunderbird
      immich-machine-learning
      qS
    ];
  };

  dconf.settings = {
    "org/virt-manager/virt-manager/connections" = {
      autoconnect = ["qemu:///system"];
      uris = ["qemu:///system"];
    };
    "org/gnome/desktop/interface".color-scheme = lib.mkForce "prefer-dark";
  };

xdg.configFile."quickshell/shell.qml".source = ./quickshell/shell.qml;
}
