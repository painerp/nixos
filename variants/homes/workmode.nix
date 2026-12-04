{
  inputs,
  lib,
  osConfig,
  pkgs,
  ...
}:

let
  cfg = osConfig.modules.workmode;
  workmode = inputs.workmode.packages.${pkgs.stdenv.hostPlatform.system}.default;
  config-file = (pkgs.formats.toml { }).generate "workmode.toml" (
    {
      inherit (cfg) region workdays;
      daily_hours = cfg.daily-hours * 1.0;
      weekly_hours = cfg.weekly-hours * 1.0;
      start_pages = cfg.start-pages;
      poll_interval = cfg.poll-interval;
      profile_dir = cfg.profile-dir;
      browser = "${osConfig.programs.firefox.finalPackage}/bin/librewolf";
      credentials_file = osConfig.age.secrets.workmode-credentials.path;
      attendance_writes = cfg.attendance-writes;
      presence_messages = cfg.presence-messages;
    }
    // lib.optionalAttrs cfg.bitwarden.enable {
      work_units = [ "bitwarden-work.service" ];
    }
    // lib.optionalAttrs cfg.tailnet.enable {
      tailnet = {
        unit = "tailscale-work.service";
        socket = "tailscale-work/tailscaled.sock";
      };
    }
    // lib.optionalAttrs cfg.mail.enable {
      mail = {
        inherit (cfg.mail) url count notify;
        token_file = osConfig.age.secrets.workmode-mailflow-token.path;
      };
    }
  );
in
{
  home.packages = [ workmode ];

  systemd.user.services.bitwarden-work = lib.mkIf cfg.bitwarden.enable {
    Unit = {
      Description = "Bitwarden for the work account (work ssh agent)";
      After = [ "graphical-session.target" ];
    };
    Service = {
      ExecStart =
        "${pkgs.bitwarden-desktop}/bin/bitwarden"
        + lib.optionalString cfg.tailnet.enable " --proxy-server=socks5://127.0.0.1:1055";
      Environment = [
        "BITWARDEN_APPDATA_DIR=%h/.local/share/bitwarden-work"
        "BITWARDEN_SSH_AUTH_SOCK=%t/bitwarden-work-ssh.sock"
      ];
      Restart = "on-failure";
    };
  };

  systemd.user.services.tailscale-work = lib.mkIf cfg.tailnet.enable {
    Unit.Description = "Work tailnet (userspace tailscaled)";
    Service = {
      Type = "notify";
      ExecStart = lib.concatStringsSep " " [
        "${osConfig.services.tailscale.package}/bin/tailscaled"
        "--tun=userspace-networking"
        "--statedir=%S/tailscale-work"
        "--socket=%t/tailscale-work/tailscaled.sock"
        "--port=${toString cfg.tailnet.udp-port}"
      ];
      StateDirectory = "tailscale-work";
      RuntimeDirectory = "tailscale-work";
      RuntimeDirectoryMode = "0700";
      Restart = "on-failure";
      RestartSec = 5;
    };
  };

  systemd.user.services.workmode = {
    Unit = {
      Description = "Zoho work mode daemon";
      After = [ "graphical-session.target" ];
      PartOf = [ "graphical-session.target" ];
      StartLimitIntervalSec = 900;
      StartLimitBurst = 5;
    };
    Service = {
      ExecStart = "${workmode}/bin/workmode daemon --config ${config-file}";
      Restart = "on-failure";
      RestartSec = 60;
      Environment = [ "PATH=/run/current-system/sw/bin" ];
    };
    Install.WantedBy = [ "graphical-session.target" ];
  };

  programs.noctalia = lib.mkIf osConfig.modules.hyprland.noctalia.enable {
    extraPackages = [ workmode ];
    settings = {
      plugins = {
        enabled = [ "painerp/work-mode" ];
        source = [
          {
            name = "official";
            kind = "git";
            location = "https://github.com/noctalia-dev/official-plugins";
            enabled = true;
          }
          {
            name = "community";
            kind = "git";
            location = "https://github.com/noctalia-dev/community-plugins";
            enabled = true;
          }
          {
            name = "nix";
            kind = "path";
            location = "${./noctalia/plugins}";
            enabled = true;
          }
        ];
      };
      widget.work-mode.type = "painerp/work-mode:widget";
      plugin_settings."painerp/work-mode" = lib.mkIf cfg.mail.enable {
        mail_count = cfg.mail.count;
        mail_notify = cfg.mail.notify;
      };
    };
  };
}
