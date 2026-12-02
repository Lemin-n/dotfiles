{
  pkgs,
  config,
  lib,
  ...
}:
let
  cfg = config.zenprland;
  hyprpaperWallpaper =
    basepath: files:
    let
      isWallpaper = file: file ? "monitor";
      hyprpaperConfig = builtins.partition (file: lib.strings.hasPrefix "wallpaper" file) (
        lib.lists.flatten (
          builtins.map (
            file:
            let
              preloadConf = "wallpaper {\n\tmonitor = ${file.monitor or ""}\n\tpath = ${basepath}/${file.name}\n\tfit_mode = cover\n}";
            in
            if isWallpaper file then
              [
                preloadConf
              ]
            else
              preloadConf
          ) files
        )
      );
    in
    lib.strings.concatLines (
      lib.lists.flatten [
        hyprpaperConfig.wrong
        hyprpaperConfig.right
      ]
    );
in
{
  options.zenprland = with pkgs.lib; {
    enable = mkEnableOption "Enable Hyprland as main WM";
    main-mod = mkOption {
      type = types.str;
      default = "SUPER";
    };
    touchpad = mkOption {
      type = types.bool;
      default = false;
    };
    username = mkOption {
      type = types.str;
    };
    keyboard = mkOption {
      type = types.submodule {
        options = {
          layout = mkOption {
            type = types.enum [ "us" ];
            default = "us";
          };
          variant = mkOption {
            type = types.enum [ "altgr-intl" ];
            default = "altgr-intl";
          };
        };
        config = { };
      };
      default = { };
    };
    layout = mkOption {
      type = types.enum [
        "master"
        "dwindle"
      ];
      default = "master";
    };
    rounding = mkOption {
      type = types.number;
      default = 10;
    };
  };

  config = {
    home.packages = with pkgs; [
      grimblast
      hyprpaper
      hyprpicker
      wl-clipboard
      wofi
      cliphist
      wl-clip-persist
      xdg-utils
      pavucontrol
      wev
    ];

    # Iterate over wallpaper folder and set default
    home.file.".config/hypr/hyprpaper.conf".text = hyprpaperWallpaper "~/.config/wallpapers" [
      {
        name = "yokohama-carrousel.jpg";
      }
      {
        name = "fujisan.jpg";
      }
      {
        name = "yokohama.jpg";
      }
      {
        name = "japan-temple.jpg";
      }
      {
        name = "sci-fi-japan.jpg";
      }
      {
        name = "miyabi.png";
        monitor = "DP-2";
      }
      {
        name = "blue-sky.png";
      }
      {
        name = "fu-hua.png";
        monitor = "DP-1";
      }
      {
        name = "thus-spoke-apocalypse.png";
      }
    ];
    #home.file.".config/hypr/hyprpaper.conf".text = ''
    #preload=
    #preload= ~/.config/wallpapers/fujisan.jpg
    #preload= ~/.config/wallpapers/yokohama.jpg
    #preload= ~/.config/wallpapers/japan-temple.jpg
    #preload= ~/.config/wallpapers/sci-fi-japan.jpg
    #preload= ~/.config/wallpapers/miyabi.png
    #preload= ~/.config/wallpapers/blue-sky.png
    #preload= ~/.config/wallpapers/fu-hua.png
    #preload= ~/.config/wallpapers/thus-spoke-apocalypse.png
    #wallpaper=,~/.config/wallpapers/miyabi.png
    #'';

    wayland.windowManager.hyprland = pkgs.lib.mkIf cfg.enable {
      systemd = {
        enableXdgAutostart = true;
        variables = [ "--all" ];
      };
      enable = true;
      settings = {
        monitor = {
          output = "";
          mode = "highres";
          position = "auto";
          scale = 1;
          bitdepth = 10;
        };

        env = {
          _args = [
            "XCURSOR_SIZE"
            "24"
          ];
        };

        on = {
          _args = [
            "hyprland.start"
            (lib.generators.mkLuaInline ''
              function()
                hl.exec_cmd("dbus-update-activation-environment --systemd --all")
                hl.exec_cmd("waybar")
                hl.exec_cmd("hyprpaper")
                hl.exec_cmd("wl-copy -f")
                hl.exec_cmd("wl-paste --type text --watch cliphist store")
                hl.exec_cmd("wl-paste --type image --watch cliphist store")
                hl.exec_cmd("alacritty")
              end
            '')
          ];
        };

        config = {
          input = {
            kb_layout = cfg.keyboard.layout;
            kb_variant = cfg.keyboard.variant;
            kb_model = "";
            kb_options = "";
            kb_rules = "";

            follow_mouse = 1;
            numlock_by_default = true;
            scroll_method = "on_button_down";
            scroll_button = 274;
            sensitivity = 0;

            touchpad.natural_scroll = cfg.touchpad;
          };

          general = {
            gaps_in = 1;
            gaps_out = 0;
            border_size = 0;
            col = {
              active_border = {
                colors = [
                  "rgba(33ccffee)"
                  "rgba(00ff99ee)"
                ];
                angle = 45;
              };
              inactive_border = "rgba(595959aa)";
            };
            layout = cfg.layout;
          };

          decoration = {
            rounding = cfg.rounding;
            blur = {
              enabled = true;
              size = 3;
              passes = 3;
              new_optimizations = true;
            };
            shadow = {
              enabled = true;
              color = lib.generators.mkLuaInline "0xee1a1a1a";
              range = 4;
              render_power = 3;
            };
          };

          animations.enabled = true;

          dwindle.preserve_split = true;

          master.new_status = "master";

          debug.disable_logs = false;
        };

        curve = {
          _args = [
            "myBezier"
            {
              type = "bezier";
              points = [
                [
                  0.05
                  0.9
                ]
                [
                  0.1
                  1.05
                ]
              ];
            }
          ];
        };

        animation = [
          {
            leaf = "windows";
            enabled = true;
            speed = 7;
            bezier = "myBezier";
          }
          {
            leaf = "windowsOut";
            enabled = true;
            speed = 7;
            bezier = "default";
            style = "popin 80%";
          }
          {
            leaf = "border";
            enabled = true;
            speed = 10;
            bezier = "default";
          }
          {
            leaf = "borderangle";
            enabled = true;
            speed = 8;
            bezier = "default";
          }
          {
            leaf = "fade";
            enabled = true;
            speed = 7;
            bezier = "default";
          }
          {
            leaf = "workspaces";
            enabled = true;
            speed = 6;
            bezier = "default";
          }
        ];

        gesture = {
          fingers = 3;
          direction = "horizontal";
          action = "workspace";
        };

        bind = [
          {
            _args = [
              "${cfg.main-mod} + A"
              (lib.generators.mkLuaInline "hl.dsp.exec_cmd(\"alacritty\")")
            ];
          }
          {
            _args = [
              "${cfg.main-mod} + ALT + code:9"
              (lib.generators.mkLuaInline "hl.dsp.window.close()")
            ];
          }
          {
            _args = [
              "${cfg.main-mod} + CTRL + code:9"
              (lib.generators.mkLuaInline "hl.dsp.exit()")
            ];
          }
          {
            _args = [
              "${cfg.main-mod} + V"
              (lib.generators.mkLuaInline "hl.dsp.window.float({ action = \"toggle\" })")
            ];
          }
          {
            _args = [
              "${cfg.main-mod} + O"
              (lib.generators.mkLuaInline "hl.dsp.window.pin({ action = \"toggle\" })")
            ];
          }
          {
            _args = [
              "${cfg.main-mod} + P"
              (lib.generators.mkLuaInline "hl.dsp.window.pseudo()")
            ];
          }
          {
            _args = [
              "${cfg.main-mod} + W"
              (lib.generators.mkLuaInline "hl.dsp.exec_cmd(\"wofi --show drun\")")
            ];
          }
          {
            _args = [
              "${cfg.main-mod} + T"
              (lib.generators.mkLuaInline "hl.dsp.exec_cmd(\"ssheleport\")")
            ];
          }

          {
            _args = [
              "${cfg.main-mod} + left"
              (lib.generators.mkLuaInline "hl.dsp.focus({ direction = \"left\" })")
            ];
          }
          {
            _args = [
              "${cfg.main-mod} + right"
              (lib.generators.mkLuaInline "hl.dsp.focus({ direction = \"right\" })")
            ];
          }
          {
            _args = [
              "${cfg.main-mod} + up"
              (lib.generators.mkLuaInline "hl.dsp.focus({ direction = \"up\" })")
            ];
          }
          {
            _args = [
              "${cfg.main-mod} + down"
              (lib.generators.mkLuaInline "hl.dsp.focus({ direction = \"down\" })")
            ];
          }

          # Switch workspaces with mainMod + [1-9]
          {
            _args = [
              "${cfg.main-mod} + 1"
              (lib.generators.mkLuaInline "hl.dsp.focus({ workspace = 1 })")
            ];
          }
          {
            _args = [
              "${cfg.main-mod} + 2"
              (lib.generators.mkLuaInline "hl.dsp.focus({ workspace = 2 })")
            ];
          }
          {
            _args = [
              "${cfg.main-mod} + 3"
              (lib.generators.mkLuaInline "hl.dsp.focus({ workspace = 3 })")
            ];
          }
          {
            _args = [
              "${cfg.main-mod} + 4"
              (lib.generators.mkLuaInline "hl.dsp.focus({ workspace = 4 })")
            ];
          }
          {
            _args = [
              "${cfg.main-mod} + 5"
              (lib.generators.mkLuaInline "hl.dsp.focus({ workspace = 5 })")
            ];
          }
          {
            _args = [
              "${cfg.main-mod} + 6"
              (lib.generators.mkLuaInline "hl.dsp.focus({ workspace = 6 })")
            ];
          }
          {
            _args = [
              "${cfg.main-mod} + 7"
              (lib.generators.mkLuaInline "hl.dsp.focus({ workspace = 7 })")
            ];
          }
          {
            _args = [
              "${cfg.main-mod} + 8"
              (lib.generators.mkLuaInline "hl.dsp.focus({ workspace = 8 })")
            ];
          }
          {
            _args = [
              "${cfg.main-mod} + 9"
              (lib.generators.mkLuaInline "hl.dsp.focus({ workspace = 9 })")
            ];
          }

          # Move active window to a workspace with mainMod + CTRL + [1-9]
          {
            _args = [
              "${cfg.main-mod} + CTRL + 1"
              (lib.generators.mkLuaInline "hl.dsp.window.move({ workspace = 1 })")
            ];
          }
          {
            _args = [
              "${cfg.main-mod} + CTRL + 2"
              (lib.generators.mkLuaInline "hl.dsp.window.move({ workspace = 2 })")
            ];
          }
          {
            _args = [
              "${cfg.main-mod} + CTRL + 3"
              (lib.generators.mkLuaInline "hl.dsp.window.move({ workspace = 3 })")
            ];
          }
          {
            _args = [
              "${cfg.main-mod} + CTRL + 4"
              (lib.generators.mkLuaInline "hl.dsp.window.move({ workspace = 4 })")
            ];
          }
          {
            _args = [
              "${cfg.main-mod} + CTRL + 5"
              (lib.generators.mkLuaInline "hl.dsp.window.move({ workspace = 5 })")
            ];
          }
          {
            _args = [
              "${cfg.main-mod} + CTRL + 6"
              (lib.generators.mkLuaInline "hl.dsp.window.move({ workspace = 6 })")
            ];
          }
          {
            _args = [
              "${cfg.main-mod} + CTRL + 7"
              (lib.generators.mkLuaInline "hl.dsp.window.move({ workspace = 7 })")
            ];
          }
          {
            _args = [
              "${cfg.main-mod} + CTRL + 8"
              (lib.generators.mkLuaInline "hl.dsp.window.move({ workspace = 8 })")
            ];
          }
          {
            _args = [
              "${cfg.main-mod} + CTRL + 9"
              (lib.generators.mkLuaInline "hl.dsp.window.move({ workspace = 9 })")
            ];
          }

          {
            _args = [
              "${cfg.main-mod} + code:108"
              (lib.generators.mkLuaInline "hl.dsp.exec_cmd(\"~/.config/script/screenshot fullscreen\")")
            ];
          }
          {
            _args = [
              "${cfg.main-mod} + SHIFT + code:108"
              (lib.generators.mkLuaInline "hl.dsp.exec_cmd(\"~/.config/script/screenshot window\")")
            ];
          }
          {
            _args = [
              "${cfg.main-mod} + CTRL + code:108"
              (lib.generators.mkLuaInline "hl.dsp.exec_cmd(\"~/.config/script/screenshot zone\")")
            ];
          }

          # Scroll through existing workspaces with mainMod + scroll
          {
            _args = [
              "${cfg.main-mod} + mouse_down"
              (lib.generators.mkLuaInline "hl.dsp.focus({ workspace = \"e+1\" })")
            ];
          }
          {
            _args = [
              "${cfg.main-mod} + mouse_up"
              (lib.generators.mkLuaInline "hl.dsp.focus({ workspace = \"e-1\" })")
            ];
          }

          {
            _args = [
              "${cfg.main-mod} + code:121"
              (lib.generators.mkLuaInline "hl.dsp.exec_cmd(\"amixer set Master toggle\")")
            ];
          }

          # binde (repeat while held)
          {
            _args = [
              "${cfg.main-mod} + code:20"
              (lib.generators.mkLuaInline "hl.dsp.window.resize({ x = -20, y = 0, relative = true })")
              { repeating = true; }
            ];
          }
          {
            _args = [
              "${cfg.main-mod} + code:21"
              (lib.generators.mkLuaInline "hl.dsp.window.resize({ x = 20, y = 0, relative = true })")
              { repeating = true; }
            ];
          }
          {
            _args = [
              "${cfg.main-mod} + code:232"
              (lib.generators.mkLuaInline "hl.dsp.exec_cmd(\"light -U 1\")")
              { repeating = true; }
            ];
          }
          {
            _args = [
              "${cfg.main-mod} + code:233"
              (lib.generators.mkLuaInline "hl.dsp.exec_cmd(\"light -A 1\")")
              { repeating = true; }
            ];
          }
          {
            _args = [
              "${cfg.main-mod} + code:122"
              (lib.generators.mkLuaInline "hl.dsp.exec_cmd(\"amixer set Master 2%-\")")
              { repeating = true; }
            ];
          }
          {
            _args = [
              "${cfg.main-mod} + code:123"
              (lib.generators.mkLuaInline "hl.dsp.exec_cmd(\"amixer set Master 2%+\")")
              { repeating = true; }
            ];
          }

          # bindm (move/resize windows with mainMod + LMB/RMB and dragging)
          {
            _args = [
              "${cfg.main-mod} + mouse:272"
              (lib.generators.mkLuaInline "hl.dsp.window.drag()")
              { mouse = true; }
            ];
          }
          {
            _args = [
              "${cfg.main-mod} + mouse:273"
              (lib.generators.mkLuaInline "hl.dsp.window.resize()")
              { mouse = true; }
            ];
          }
        ];
      };
      #debug = {
      #  disable_logs = false;
      #};
    };
  };
}
