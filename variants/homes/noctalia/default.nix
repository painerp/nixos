{
  config,
  inputs,
  lib,
  osConfig,
  pkgs,
  ...
}:

let
  session-action = {
    countdown_seconds = 0.0;
    enabled = true;
    variant = "default";
  };
  outputs = lib.filter (o: o != "") (
    map (m: lib.head (lib.splitString "," m)) osConfig.modules.hyprland.monitors
  );
  lockscreen-widget = output: {
    inherit output;
    placement_width = 1920.0;
    placement_height = 1200.0;
    rotation = 0.0;
  };
  lockscreen-widgets = output: {
    "lockscreen-login-box@${output}" = lockscreen-widget output // {
      type = "login_box";
      cx = 960.0;
      cy = 1018.0;
      box_width = 810.0;
      box_height = 196.0;
      settings = {
        background_color = "surface_container";
        background_opacity = 0.88;
        background_radius = 12.0;
        center_password_text = true;
        input_opacity = 1.0;
        input_radius = 6.0;
        layout = "regular";
        show_caps_lock = true;
        show_keyboard_layout = true;
        show_login_button = true;
        show_media = true;
        show_media_controls = true;
        show_password_reveal = true;
        show_session_buttons = true;
        show_unlock_hint = false;
        show_weather = false;
      };
    };
    "lockscreen-clock@${output}" = lockscreen-widget output // {
      type = "clock";
      cx = 960.0;
      cy = 216.0;
      box_width = 448.0;
      box_height = 176.0;
      settings = {
        background = false;
        shadow = true;
      };
    };
    "lockscreen-date@${output}" = lockscreen-widget output // {
      type = "clock";
      cx = 960.0;
      cy = 344.0;
      box_width = 512.0;
      box_height = 64.0;
      settings = {
        background = false;
        center_text = true;
        clock_style = "digital";
        format = "{:%a, %d %b %Y}";
      };
    };
  };
in
{
  imports = [ inputs.noctalia.homeModules.default ];

  programs.noctalia = lib.mkIf (osConfig.modules.hyprland.noctalia.enable) {
    enable = true;
    package = inputs.noctalia.packages.${pkgs.stdenv.hostPlatform.system}.default.overrideAttrs (old: {
      patches = (old.patches or [ ]) ++ [ ./attached-panel.patch ];
    });
    systemd.enable = true;
    settings = {
      accessibility.font_scale = 0.95;
      audio = {
        enable_overdrive = true;
        spectrum_frame_rate = 120;
      };
      bar.default = {
        background_opacity = 0.6;
        capsule = true;
        capsule_padding = 8.0;
        contact_shadow = false;
        margin_ends = "5%";
        start = [
          "control-center"
          "session"
          "launcher"
          "clock"
          "wallpaper"
          "workspaces"
        ];
        center = [
          "active_window"
          "clipboard"
        ];
        end = [
          "media"
          "tray"
          "volume"
          "input_volume"
          "network"
          "bluetooth"
          "brightness"
        ]
        ++ lib.optionals osConfig.modules.workmode.enable [ "work-mode" ]
        ++ [
          "caffeine"
          "battery"
          "notifications"
        ];
      };
      battery.warning_threshold = 20;
      bluetooth.connection_notifications = true;
      control_center.hidden_tabs = [
        "weather"
      ]
      ++ lib.optionals (!osConfig.modules.hyprland.battery) [
        "monitor"
        "power"
      ];
      # same timeline as hypridle.nix
      idle.behavior = {
        dim = {
          enabled = true;
          timeout = 150;
          action = "command";
          command = "brightnessctl -s set 10 && brightnessctl -sd rgb::kbd_backlight set 0";
          resume_command = "brightnessctl -r && brightnessctl -rd rgb::kbd_backlight";
        };
        lock = {
          enabled = true;
          timeout = 300;
          action = "lock";
        };
        screen-off = {
          enabled = true;
          timeout = 380;
          action = "screen_off";
        };
        suspend = {
          enabled = true;
          timeout = 600;
          action = "suspend";
        };
      };
      lockscreen = {
        blur_intensity = 0.9;
        blurred_desktop = true;
      };
      lockscreen_widgets = {
        enabled = true;
        schema_version = 2;
        widget_order = lib.concatMap (o: builtins.attrNames (lockscreen-widgets o)) outputs;
        widget = lib.mergeAttrsList (map lockscreen-widgets outputs);
      };
      shell = {
        font_family = "JetBrainsMono NFM ExtraBold";
        launch_apps_as_systemd_services = true;
        polkit_agent = true;
        launcher = {
          app_grid = true;
          provider_prefix = "!";
          show_app_actions = true;
        };
        panel = {
          clipboard_placement = "attached";
          launcher_placement = "attached";
          open_near_click_clipboard = true;
          open_near_click_control_center = true;
          open_near_click_launcher = true;
          open_near_click_session = true;
          polkit_placement = "attached";
          transparency_mode = "glass";
        };
        screenshot.directory = "${config.home.homeDirectory}/Pictures/Screenshot";
        session = {
          grid = true;
          actions = [
            (
              session-action
              // {
                action = "lock";
                shortcut = "1";
              }
            )
            (
              session-action
              // {
                action = "logout";
                shortcut = "2";
              }
            )
            (
              session-action
              // {
                action = "lock_and_suspend";
                shortcut = "3";
                glyph = "moon";
                label = "Suspend";
              }
            )
            (
              session-action
              // {
                action = "reboot";
                shortcut = "4";
              }
            )
            (
              session-action
              // {
                action = "shutdown";
                shortcut = "5";
                variant = "destructive";
              }
            )
          ];
        };
      };
      theme = {
        builtin = "Noctalia";
        community_palette = "Oxocarbon";
        mode = "dark";
        source = "builtin";
        wallpaper_scheme = "m3-content";
      };
      wallpaper.enabled = false;
      weather.enabled = false;
      widget = {
        active_window = {
          display = "text_only";
          interactive = false;
          min_length = 0;
          show_tooltip = false;
        };
        brightness.enabled = false;
        clipboard.enabled = false;
        clock.format = "{:%H:%M %a, %d %b}";
        control-center.color = "primary";
        input_volume.hide_label_when_muted = true;
        media.enabled = false;
        network = {
          show_label = false;
          show_vpn_label = true;
        };
        session.enabled = false;
        tray.hide_passive = false;
        volume.hide_label_when_muted = true;
        wallpaper.enabled = false;
        workspaces = {
          font_scale = 1.1;
          hide_when_empty = true;
        };
      };
    };
  };
}
