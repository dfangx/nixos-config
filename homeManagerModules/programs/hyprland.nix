{ config, pkgs, lib, inputs, ... }:
let
  cursorName = "HyprBibataModernClassicSVG";
in
{
  imports = [
    ./hyprcursor.nix
  ];

  options.hyprland.enable = lib.mkEnableOption "Enable hyprland";

  config = lib.mkIf config.hyprland.enable {
    hyprcursor.enable = lib.mkDefault true;

    nixpkgs.overlays = [
      inputs.hyprland-contrib.overlays.default
    ];

    home = {
      sessionVariables = {
        XDG_SESSION_DESKTOP = "Hyprland";
        XDG_CURRENT_DESKTOP = "Hyprland";
      };
      file = {
        "${config.xdg.configHome}/uwsm/env".text = ''
          export NIXOS_OZONE_WL=1
          export XDG_CURRENT_DESKTOP=${config.home.sessionVariables.XDG_CURRENT_DESKTOP}
          export XDG_SESSION_TYPE=${config.home.sessionVariables.XDG_SESSION_TYPE}
          export XDG_SESSION_DESKTOP=${config.home.sessionVariables.XDG_SESSION_DESKTOP}
          export MOZ_ENABLE_WAYLAND=${toString config.home.sessionVariables.MOZ_ENABLE_WAYLAND}
          export GDK_BACKEND=${config.home.sessionVariables.GDK_BACKEND}
          export CLUTTER_BACKEND=${config.home.sessionVariables.CLUTTER_BACKEND}
          export QT_AUTO_SCREEN_SCALE_FACTOR=${toString config.home.sessionVariables.QT_AUTO_SCREEN_SCALE_FACTOR}
          export QT_QPA_PLATFORM=${config.home.sessionVariables.QT_QPA_PLATFORM}
          export QT_WAYLAND_DISABLE_WINDOWDECORATION=${toString config.home.sessionVariables.QT_WAYLAND_DISABLE_WINDOWDECORATION}
          export QT_QPA_PLATFORM_THEME=qt5ct
          export QS_ICON_THEME=Papirus
        '';
        "${config.xdg.configHome}/uwsm/env-hyprland".text = ''
          export HYPRCURSOR_THEME = ${cursorName}"
          export HYPRCRSOR_SIZE = ${toString config.home.pointerCursor.size}"
        '';
      };
    };
    wayland.windowManager.hyprland = {
      enable = true;
      package = null;
      configType = "lua";
      systemd = {
        enable = false;
        variables = [ "--all" ];
      };
      xwayland.enable = true;
      plugins = [
        # inputs.hyprland-virtual-desktops.packages.${pkgs.system}.default
        # inputs.hyprspace.packages.${pkgs.system}.default
      ];
      settings = let
        mainMod = "SUPER";
        wpctl = "${lib.getExe' pkgs.wireplumber "wpctl"}";
        notifyctl = "${lib.getExe (pkgs.callPackage ../../pkgs/notifyctl { })}";
        uwsm = lib.getExe pkgs.uwsm;
        uwsmLaunch = "${uwsm} app --";
      in
      {
        # source = [
        #   "${config.xdg.configHome}/hypr/colors-hyprland.conf"
        # ];
        on = [
          {
            _args = [
              "hyprland.start"
              (lib.generators.mkLuaInline ''
                function()
                  hl.exec_cmd("${uwsmLaunch} ${lib.getExe pkgs.xrandr} --noprimary")
                  hl.exec_cmd("${uwsmLaunch} ${config.home.sessionVariables.TERM} --class term-general")
                  hl.exec_cmd("[workspace 1]${uwsmLaunch} ${config.home.sessionVariables.BROWSER}")
                  hl.exec_cmd("[workspace 1]${uwsmLaunch} ${lib.getExe pkgs.feishin}")
                  hl.exec_cmd("hyprctl setcursor ${cursorName} ${toString config.home.pointerCursor.size}")
                end
              '') 
            ];
          }
          # "${uwsmLaunch} ${lib.getExe pkgs.hyprdim}"
        ];

        # dwindle = {
        #   preserve_split = true;
        #   pseudotile = true;
        # };

        config = {
          master = {
            mfact = 0.550000;
            new_status = "master";
            new_on_top = true;
          };

          general = {
            border_size = 4;
            gaps_in = 5;
            gaps_out = 10;
            layout = "master";
          };

          input = {
            follow_mouse = 2;
            kb_layout = "us";
            repeat_delay = 250;
            repeat_rate = 50;
            sensitivity = 0.5;
            scroll_button = 13;

            touchpad = {
              clickfinger_behavior = true;
              disable_while_typing = true;
              drag_lock = true;
              middle_button_emulation = true;
              natural_scroll = true;
              tap_to_click = true;
            };
          };

          misc = {
            allow_session_lock_restore = true;
            disable_hyprland_logo = true;
            disable_splash_rendering = true;
            enable_swallow = false;
            key_press_enables_dpms = true;
            mouse_move_enables_dpms = true;
            mouse_move_focuses_monitor = false;
            swallow_regex = "^(Alacritty)$";
            on_focus_under_fullscreen = 1;
            exit_window_retains_fullscreen = false;
            vrr = 1;
            initial_workspace_tracking = true;
          };

          ecosystem = {
            no_update_news = true;
            no_donation_nag = true;
          };

          gestures = {
            # workspace_swipe = true;
            workspace_swipe_cancel_ratio = 0.150000;
          };

          decoration = {
            rounding = 10;

            shadow = {
              enabled = true;
              # color = "rgba(1a1a1aee)";
              range = 4;
              render_power = 3;
            };

            blur = {
              enabled = true;
              new_optimizations = true;
              passes = 3;
              size = 4;
              ignore_opacity = true;
            };
          };
        };

        animation = [
          {
            leaf = "border";
            enabled = true; 
            speed = 10;
            bezier = "default";
          }
          {
            leaf = "fade";
            enabled = true;
            speed = 7;
            bezier = "default";
          }
          {
            leaf = "windows";
            enabled = true;
            speed = 7;
            bezier = "default";
          }
          {
            leaf = "windowsOut";
            enabled = true;
            speed = 7;
            bezier = "default";
            style = "popin 80%";
          }
          {
            leaf = "workspaces";
            enabled = true;
            speed = 6;
            bezier = "default";
          }
        ];
        curve = [
          {
            _args = [
              "easeInBack"
              {
                type = "bezier";
                points = lib.generators.mkLuaInline "{ { 0.360000, 0 }, { 0.660000, -0.560000 } }";
              }
            ];
          }
          {
            _args = [
              "easeInCirc"
              {
                type = "bezier";
                points = lib.generators.mkLuaInline " { { 0.550000, 0 }, { 1, 0.450000 } }";
              }
            ];
          }
          {
            _args = [
              "easeInCubic"
              {
                type = "bezier";
                points = lib.generators.mkLuaInline "{ { 0.320000, 0 }, { 0.670000, 0 } }";
              }
            ];
          }
          {
            _args = [
              "easeInExpo"
              {
                type = "bezier";
                points = lib.generators.mkLuaInline " { { 0.700000, 0 }, { 0.840000, 0 } }";
              }
            ];
          }




          {
            _args = [
              "easeInOutBack"
              {
                type = "bezier";
                points = lib.generators.mkLuaInline " { { 0.680000, -0.600000 }, { 0.320000, 1.600000 } }";
              }
            ];
          }
          {
            _args = [
              "easeInOutCirc"
              {
                type = "bezier";
                points = lib.generators.mkLuaInline " { { 0.850000, 0 }, { 0.150000, 1 } }";
              }
            ];
          }
          {
            _args = [
              "easeInOutCubic"
              {
                type = "bezier";
                points = lib.generators.mkLuaInline " { { 0.650000, 0 }, { 0.350000, 1 } }";
              }
            ];
          }
          {
            _args = [
              "easeInOutExpo"
              {
                type = "bezier";
                points = lib.generators.mkLuaInline " { { 0.870000, 0 }, { 0.130000, 1 } }";
              }
            ];
          }
          {
            _args = [
              "easeInOutQuad"
              {
                type = "bezier";
                points = lib.generators.mkLuaInline " { { 0.450000, 0 }, { 0.550000, 1 } }";
              }
            ];
          }
          {
            _args = [
              "easeInOutQuart"
              {
                type = "bezier";
                points = lib.generators.mkLuaInline " { { 0.760000, 0 }, { 0.240000, 1 } }";
              }
            ];
          }
          {
            _args = [
              "easeInOutQuint"
              {
                type = "bezier";
                points = lib.generators.mkLuaInline " { { 0.830000, 0 }, { 0.170000, 1 } }";
              }
            ];
          }
          {
            _args = [
              "easeInOutSine"
              {
                type = "bezier";
                points = lib.generators.mkLuaInline " { { 0.370000, 0 }, { 0.630000, 1 } }";
              }
            ];
          }
          {
            _args = [
              "easeInQuad"
              {
                type = "bezier";
                points = lib.generators.mkLuaInline "{ { 0.110000, 0 }, { 0.500000, 0 } }";
              }
            ];
          }
          {
            _args = [
              "easeInQuart"
              {
                type = "bezier";
                points = lib.generators.mkLuaInline "{ { 0.500000, 0 }, { 0.750000, 0 } }";
              }
            ];
          }
          {
            _args = [
              "easeInQuint"
              {
                type = "bezier";
                points = lib.generators.mkLuaInline "{ { 0.640000, 0 }, { 0.780000, 0 } }";
              }
            ];
          }
          {
            _args = [
              "easeInSine"
              {
                type = "bezier";
                points = lib.generators.mkLuaInline "{ { 0.120000, 0 }, { 0.390000, 0 } }";
              }
            ];
          }
          {
            _args = [
              "easeOutCubic"
              {
                type = "bezier";
                points = lib.generators.mkLuaInline "{ { 0.330000, 1 }, { 0.680000, 1 } }";
              }
            ];
          }
          {
            _args = [
              "easeOutExpo"
              {
                type = "bezier";
                points = lib.generators.mkLuaInline "{ { 0.160000, 1 }, { 0.300000, 1 } }";
              }
            ];
          }
          {
            _args = [
              "easeOutQuad"
              {
                type = "bezier";
                points = lib.generators.mkLuaInline "{ { 0.500000, 1 }, { 0.890000, 1 } }";
              }
            ];
          }
          {
            _args = [
              "easeOutQuart"
              {
                type = "bezier";
                points = lib.generators.mkLuaInline "{ { 0.250000, 1 }, { 0.500000, 1 } }";
              }
            ];
          }
          {
            _args = [
              "easeOutQuint"
              {
                type = "bezier";
                points = lib.generators.mkLuaInline "{ { 0.220000, 1 }, { 0.360000, 1 } }";
              }
            ];
          }
          {
            _args = [
              "easeOutSine"
              {
                type = "bezier";
                points = lib.generators.mkLuaInline "{ { 0.610000, 1 }, { 0.880000, 1 } }";
              }
            ];
          }
          {
            _args = [
              "easeOutCirc"
              {
                type = "bezier";
                points = lib.generators.mkLuaInline "{ { 0, 0.550000 }, { 0.450000, 1 } }";
              }
            ];
          }
          {
            _args = [
              "easeOutBack"
              {
                type = "bezier";
                points = lib.generators.mkLuaInline "{ { 0.340000, 1.560000 }, { 0.640000, 1 } }";
              }
            ];
          }
          {
            _args = [
              "linear"
              {
                type = "bezier";
                points = lib.generators.mkLuaInline "{ { 0, 0 }, { 1, 1 } }";
              }
            ];
          }
        ];

        window_rule = [ 
          {
            match = {
              class = "^(^(io.github.ebonjaeger.bluejay)$)$";
            };
            float = true;
            size  = lib.generators.mkLuaInline "{ \"(monitor_w*0.6)\", \"(monitor_h*0.75)\" }";
          }
          {
            match = {
              class = "^(^(Alacritty)$)$";
            };
              opacity = "0.55";
          }
          {
            match = {
              class = "^(^(foot)$)$";
            };
            opacity = "0.55";
          }
          {
            match = {
              class = "^(^(term-general)$)$";
            };
            opacity = "0.55";
          }
          {
            match = {
              class = "^(^(term-general)$)$";
            };
            workspace = "2";
          }
          {
            match = {
              class = "^(^(org.pulseaudio.pavucontrol)$)$";
            };
            float = true;
          }
          {
            match = {
              class = "^(^(org.pulseaudio.pavucontrol)$)$";
            };
            size  = lib.generators.mkLuaInline "{ \"(monitor_w*0.6)\", \"(monitor_h*0.75)\" }";
          }
          {
            match = {
              title = "^(^(Steam Big Picture Mode)$)$";
            };
            suppress_event  = "maximize";
          }
          {
            match = {
              title = "^(^(Steam Big Picture Mode)$)$";
            };
            fullscreen_state = 3;
          }
        ];

        bind = let
          playerctl = "${lib.getExe pkgs.playerctl}";
          brightnessctl = "${lib.getExe pkgs.brightnessctl}";
          hyprshutdown = "${lib.getExe pkgs.hyprshutdown}";
          playerctlScript = pkgs.writeShellScriptBin "playerctlScript" ''
            ${playerctl} metadata -f '{{title}},{{artist}}'
          '';
        in
        [
          {
            _args = [
              "${mainMod} + SHIFT + q"
              (lib.generators.mkLuaInline "hl.dsp.window.close()")
            ];
          }
          {
            _args = [
              "${mainMod} + SHIFT + e"  
              (lib.generators.mkLuaInline "hl.dsp.exec_cmd(\"${uwsmLaunch} ${hyprshutdown}\")")
            ];
          }
          {
            _args = [
              "${mainMod} + space "
              (lib.generators.mkLuaInline "hl.dsp.window.float({action = \"toggle\"})" )
            ];
          }
          {
            _args = [
              "${mainMod} + semicolon"
              (lib.generators.mkLuaInline "hl.dsp.exec_cmd(\"${uwsmLaunch} ${config.home.sessionVariables.TERM}\")")
            ];
          }
          {
            _args = [
              "${mainMod} + b"
              (lib.generators.mkLuaInline "hl.dsp.exec_cmd(\"${uwsmLaunch} ${config.home.sessionVariables.BROWSER}\")")
            ];
          }
          {
            _args = [
              "${mainMod} + d"
              (lib.generators.mkLuaInline "hl.dsp.exec_cmd(\"${lib.getExe pkgs.fuzzel}\")")
            ];
          }
          {
            _args = [
              "${mainMod} + SHIFT + s"
              (lib.generators.mkLuaInline "hl.dsp.exec_cmd(\"${uwsmLaunch}  ${lib.getExe pkgs.grimblast} --notify copysave area ${config.xdg.userDirs.pictures}/$(date +%Y)/screenshots/$(date +%F_%H%M%S).png\")")
            ];
          }
          {
            _args = [
              "${mainMod} + SHIFT + return"
              (lib.generators.mkLuaInline "hl.dsp.layout(\"swapwithmaster master\")")
            ];
          }
          {
            _args = [
              "${mainMod} + SHIFT + r"
              (lib.generators.mkLuaInline "hl.dsp.exec_cmd(\"hyprctl reload\")")
            ];
          }
          {
            _args = [
              "${mainMod} + f"
              (lib.generators.mkLuaInline "hl.dsp.window.fullscreen({mode = \"fullscreen\", action = \"toggle\"})")
            ];
          }
          {
            _args = [
              "${mainMod} + p"
              (lib.generators.mkLuaInline "hl.dsp.exec_cmd(\"${uwsmLaunch} ${config.home.sessionVariables.PSWD_MGR}\")")
            ];
          }
          { 
            _args = [ 
              "xF86AudioMute"
              (lib.generators.mkLuaInline "hl.dsp.exec_cmd(\"${uwsmLaunch} ${wpctl} set-mute @DEFAULT_AUDIO_SINK@ toggle && ${wpctl} get-volume @DEFAULT_AUDIO_SINK@ | awk '{print $2*100 \\\" \\\" $3}' | ${notifyctl} audio\")" )
            ]; 
          }
          { 
            _args = [ 
              "xF86MonBrightnessUp"
              (lib.generators.mkLuaInline "hl.dsp.exec_cmd(\"${uwsmLaunch} ${brightnessctl} -m s +2% | cut -d, -f4 | ${notifyctl} backlight\")" )
            ]; 
          }
          { 
            _args = [ "xF86MonBrightnessdown" 
              (lib.generators.mkLuaInline "hl.dsp.exec_cmd(\"${uwsmLaunch} ${brightnessctl} -m s 2%- | cut -d, -f4 | ${notifyctl} backlight\")" )
            ]; 
          }
          { 
            _args = [ 
              "xF86AudioPlay"
              (lib.generators.mkLuaInline "hl.dsp.exec_cmd(\"${uwsmLaunch} ${playerctl} play-pause && ${playerctlScript} | ${notifyctl} mpris\")" )
            ]; 
          }
          { 
            _args = [ 
              "xF86AudioNext"
              (lib.generators.mkLuaInline "hl.dsp.exec_cmd(\"${uwsmLaunch} ${playerctl} next && ${playerctlScript} | ${notifyctl} mpris\")" )
            ]; 
          }
          { 
            _args = [ 
              "xF86AudioPrev"
              (lib.generators.mkLuaInline "hl.dsp.exec_cmd(\"${uwsmLaunch} ${playerctl} previous && ${playerctlScript} | ${notifyctl} mpris\")" )
            ]; 
          }
          { 
            _args = [ 
              "xF86AudioStop"
              (lib.generators.mkLuaInline "hl.dsp.exec_cmd(\"${uwsmLaunch} ${playerctl} stop && ${playerctlScript} | ${notifyctl} mpris\")" )
            ]; 
          }
          { 
            _args = [ 
              "${mainMod} + xF86AudioMute"
              (lib.generators.mkLuaInline "hl.dsp.exec_cmd(\"${uwsmLaunch} ${playerctl} play-pause && ${playerctlScript} | ${notifyctl} mpris\")")
            ]; 
          }
          { 
            _args = [ 
              "${mainMod} + xF86AudioRaiseVolume"
              (lib.generators.mkLuaInline "hl.dsp.exec_cmd(\"${uwsmLaunch} ${playerctl} next && ${playerctlScript} | ${notifyctl} mpris\")")
            ]; 
          }
          { 
            _args = [ 
              "${mainMod} + xF86AudioLowerVolume"
              (lib.generators.mkLuaInline "hl.dsp.exec_cmd(\"${uwsmLaunch} ${playerctl} previous && ${playerctlScript} | ${notifyctl} mpris\")")
            ]; 
          }

          { 
            _args = [
              "${mainMod} + h"
              (lib.generators.mkLuaInline "hl.dsp.focus({direction = 'l'})")
            ];
          }
          {
            _args = [
              "${mainMod} + l"
              (lib.generators.mkLuaInline "hl.dsp.focus({direction = 'r'})")
            ];
          }
          {
            _args = [
              "${mainMod} + k"
              (lib.generators.mkLuaInline "hl.dsp.focus({direction = 'u'})")
            ];
          }
          {
            _args = [
              "${mainMod} + j"
              (lib.generators.mkLuaInline "hl.dsp.focus({direction = 'd'})")
            ];
          }

          { 
            _args = [ 
              "${mainMod} + SHIFT + h" 
              (lib.generators.mkLuaInline "hl.dsp.window.resize({x = -10, y = 0})" )
            ];
          }
          { 
            _args = [ 
              "${mainMod} + SHIFT + l" 
              (lib.generators.mkLuaInline "hl.dsp.window.resize({x = 10, y = 0})" )
            ]; 
          }
          { 
            _args = [ 
              "${mainMod} + SHIFT + k"
              (lib.generators.mkLuaInline "hl.dsp.window.resize({x = 0, y = 10})" )
            ]; 
          }
          { 
            _args = [ 
              "${mainMod} + SHIFT + j" 
              (lib.generators.mkLuaInline "hl.dsp.window.resize({x = 0, y = -10})" )
            ]; 
          }
          {
            _args = [
              "xF86AudioRaiseVolume"
              (lib.generators.mkLuaInline "hl.dsp.exec_cmd(\"${uwsmLaunch} ${wpctl} set-volume -l 1.5 @DEFAULT_AUDIO_SINK@ 3.0%+ && printf \\\"%.0f\\\" $(${wpctl} get-volume @DEFAULT_AUDIO_SINK@ | awk '{print $2*100/150*100 \\\" \\\" $3}') | ${notifyctl} audio\")")
              { repeating = true; } 
            ];
          }
          {
            _args = [
              "xF86AudioLowerVolume"
              (lib.generators.mkLuaInline "hl.dsp.exec_cmd(\"${uwsmLaunch} ${wpctl} set-volume -l 1.5 @DEFAULT_AUDIO_SINK@ 3.0%- && printf \\\"%.0f\\\" $(${wpctl} get-volume @DEFAULT_AUDIO_SINK@ | awk '{print $2*100/150*100 \\\" \\\" $3}') | ${notifyctl} audio\")")
              { repeating = true; } 
            ];
          }
          {
            _args = [
              "${mainMod} + mouse:272"
              (lib.generators.mkLuaInline "hl.dsp.window.drag()")
              { mouse = true; }
            ];
          }
          {
            _args = [
              "${mainMod} + mouse:273"
              (lib.generators.mkLuaInline "hl.dsp.window.resize()")
              { mouse = true; }
            ];
          }
        ]
        ++ (
          # workspaces
          builtins.concatLists (builtins.genList (
            x: let
              ws = let
                c = (x + 1) / 10;
              in
              builtins.toString (x + 1 - (c * 10));
            in [
              {
                _args = [
                  "${mainMod} + ${ws}"
                  (lib.generators.mkLuaInline "hl.dsp.focus({workspace = ${toString (x + 1)}})")
                ];
              }
              {
                _args = [
                  "${mainMod} + SHIFT + ${ws}"
                  (lib.generators.mkLuaInline "hl.dsp.window.move({workspace = ${toString (x + 1)}, follow = false})")
                ];
              }
              {
                _args = [
                  "${mainMod} + CTRL + ${ws}"
                  (lib.generators.mkLuaInline "hl.dsp.window.move({workspace = ${toString (x + 1)}, follow = true})")
                ];
              }
            ]
          )
          10)
        );

        env = [
                  # "NIXOS_OZONE_WL,1"
                  # "XDG_CURRENT_DESKTOP,${config.home.sessionVariables.XDG_CURRENT_DESKTOP}"
                  # "XDG_SESSION_TYPE,${config.home.sessionVariables.XDG_SESSION_TYPE}"
                  # "XDG_SESSION_DESKTOP,${config.home.sessionVariables.XDG_SESSION_DESKTOP}"
                  # "MOZ_ENABLE_WAYLAND,${toString config.home.sessionVariables.MOZ_ENABLE_WAYLAND}"
                  # "QT_QPA_PLATFORM,${config.home.sessionVariables.QT_QPA_PLATFORM}"
                  # "GDK_BACKEND,${config.home.sessionVariables.GDK_BACKEND}"
                  # "CLUTTER_BACKEND,${config.home.sessionVariables.CLUTTER_BACKEND}"
                  # "QT_AUTO_SCREEN_SCALE_FACTOR,${toString config.home.sessionVariables.QT_AUTO_SCREEN_SCALE_FACTOR}"
                  # "QT_WAYLAND_DISABLE_WINDOWDECORATION,${toString config.home.sessionVariables.QT_WAYLAND_DISABLE_WINDOWDECORATION}"
                  # "HYPRCURSOR_THEME,${cursorName}"
                  # "HYPRCRSOR_SIZE,${toString config.home.pointerCursor.size}"
        ];
      };
    };
  };
}
