{ config, pkgs, lib, inputs, ... }:
{
  config = lib.mkIf config.hyprland.enable {
    wayland.windowManager.hyprland = {
      settings = {
        monitor = [
          {
            output = "DP-1";
            mode = "2560x1440@170.02Hz";
            position = "0x0";
            scale = "1";
          }
          {
            output = "DP-3";
            mode = "2560x1440@170.02Hz";
            position = "2560x0";
            scale = "1";
          }
          {
            output = "desc:Technical Concepts Ltd Beyond TV 0x00010000";
            mode = "3840x2160@60.0Hz";
            position = "auto-right";
            scale = "2.6666667";
            vrr = 0;
          }
        ];

        workspace_rule = [
          {
            workspace = "10";
            monitor = "desc:Technical Concepts Ltd Beyond TV 0x00010000";
            default = true;
          }
        ]
        ++
        (
          # workspaces
          builtins.concatLists (builtins.genList (
            x: let
              ws = let
                c = (x + 1) / 10;
              in
              x + 1 - (c * 10);
            in [
              (
              if (ws == 1)
              then 
                {
                  workspace = "${builtins.toString ws}";
                  monitor = "DP-1";
                  default = true;
                }
              else 
                if (ws == 2)
                then 
                  {
                    workspace = "${builtins.toString ws}";
                    monitor = "DP-3";
                    default = true;
                  }
                else 
                  if (ws / 2 * 2 == ws)
                  then
                    {
                      workspace = "${builtins.toString ws}";
                      monitor = "DP-3";
                    }
                  else
                    {
                      workspace = "${builtins.toString ws}";
                      monitor = "DP-1";
                    }
              )
            ]
          )
          10)
        );
      };
    };
  };
}
