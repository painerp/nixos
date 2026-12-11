{
  inputs,
  lib,
  config,
  pkgs,
  pkgs-unstable,
  ...
}:

let
  cfg = config.modules.packages;
  makeOption =
    defaultVal:
    lib.mkOption {
      type = lib.types.bool;
      default = if cfg.full then true else defaultVal;
    };
in
{
  options.modules.packages = {
    full = lib.mkOption {
      type = lib.types.bool;
      default = false;
    };
    video = makeOption false;
    image = makeOption false;
    office = makeOption false;
    desktop = makeOption false;
    desktop-extras = makeOption false;
    gaming = makeOption false;
    tor = makeOption false;
    communication = makeOption false;
    dev = makeOption false;
    crypto = makeOption false;
    vm = lib.mkOption {
      type = lib.types.bool;
      default = false;
    };
  };

  config = {
    environment.systemPackages =
      with pkgs;
      [
        vim
        nano
        eza
        dig
        htop
        git
        home-manager
        gdu
        fd
        jq
        ripgrep
        ffmpeg
        zoxide
        zip
        unzip
        tealdeer
        screen
        smartmontools
      ]
      ++ (
        if cfg.desktop then
          [
            brave
            nomacs
            kdePackages.kate
            kdePackages.ark
            vlc
            vorta
            gparted
            xfconf
          ]
          ++ (
            if config.modules.amd.enable then
              [ btop_amd ]
            else
              (if config.modules.nvidia.enable then [ btop_nvidia ] else [ btop ])
          )
        else
          [ ]
      )
      ++ (
        if cfg.desktop-extras then
          [
            inputs.apod-wallpaper.packages.${pkgs.stdenv.hostPlatform.system}.default
            easyeffects
            nextcloud-client
            keepassxc
            bitwarden-desktop
          ]
        else
          [ ]
      )
      ++ (
        if cfg.video then
          [
            pkgs-unstable.freetube
            handbrake
            kdePackages.kdenlive
            yt-dlp
            (pkgs.wrapOBS { plugins = with pkgs.obs-studio-plugins; [ advanced-scene-switcher ]; })
          ]
        else
          [ ]
      )
      ++ (
        if cfg.office then
          [
            libreoffice
            hunspell
            hunspellDicts.de_DE
            kdePackages.okular
            obsidian
          ]
        else
          [ ]
      )
      ++ (
        if cfg.image then
          [
            krita
            # upscayl
          ]
        else
          [ ]
      )
      ++ (
        if cfg.gaming then
          [
            mangohud
            heroic
            protonup-ng
            steamguard-cli
            prismlauncher
            runelite
          ]
        else
          [ ]
      )
      ++ (
        if cfg.tor then
          [
            tor-browser
            nyx
            proton-vpn
          ]
        else
          [ ]
      )
      ++ (
        if cfg.communication then
          [
            # shortcut: teamspeak removed the beta5.2 download, drop once nixpkgs-unstable ships beta5.3
            (pkgs-unstable.teamspeak6-client.overrideAttrs (
              finalAttrs: _: {
                version = "6.0.0-beta5.3";
                src = fetchurl {
                  url = "https://files.teamspeak-services.com/pre_releases/client/${finalAttrs.version}/teamspeak-client.tar.xz";
                  hash = "sha256-huSjPe8suSKbhvvaNLsRKYVfu76YcM6oIUGZFL83jTU=";
                };
              }
            ))
            vesktop
            signal-desktop
          ]
        else
          [ ]
      )
      ++ (
        if cfg.dev then
          [
            anydesk
            direnv
            forgejo-cli
            llm-agents.claude-code
            ungoogled-chromium
            nixfmt
            nixd
            inputs.nix-deploy.packages.${pkgs.stdenv.hostPlatform.system}.default
            inputs.agenix.packages.${pkgs.stdenv.hostPlatform.system}.default
            (python3.withPackages (python-pkgs: [
              python-pkgs.pytest
              python-pkgs.requests
            ]))
            tokei
            webstorm
            rust-rover
            pycharm
            intellij-idea
            eduvpn-client
            pkgs-unstable.pince
          ]
        else
          [ ]
      )
      ++ (
        if cfg.crypto then
          [
            electrum
            monero-gui
          ]
        else
          [ ]
      );

    programs = {
      steam = {
        enable = cfg.gaming;
        gamescopeSession.enable = true;
      };
      gamemode.enable = cfg.gaming;
      kdeconnect.enable = cfg.desktop-extras;
      xfconf.enable = cfg.desktop;
      nix-ld.enable = cfg.dev;
      thunar = {
        enable = cfg.desktop;
        plugins = with pkgs; [
          thunar-archive-plugin
          thunar-volman
        ];
      };
      nh = {
        enable = true;
        clean = {
          enable = true;
          extraArgs = "--keep-since 30d --keep 15";
        };
        flake = "/etc/nixos";
      };
      java = {
        enable = cfg.dev;
        package = pkgs.jdk;
      };
      firefox = {
        enable = cfg.desktop;
        # librewolf ignores /etc/firefox/policies
        package = pkgs.librewolf.override { extraPolicies = config.programs.firefox.policies; };
        policies = {
          DisableTelemetry = true;
          DisableFirefoxStudies = true;
          Preferences =
            lib.mapAttrs
              (_: Value: {
                inherit Value;
                Status = "default";
              })
              {
                "cookiebanners.service.mode.privateBrowsing" = 1;
                "cookiebanners.service.mode" = 1;
                "privacy.donottrackheader.enabled" = false;
                "privacy.fingerprintingProtection" = true;
                "privacy.resistFingerprinting" = true;
                "privacy.trackingprotection.emailtracking.enabled" = true;
                "privacy.trackingprotection.enabled" = true;
                "privacy.trackingprotection.fingerprinting.enabled" = true;
                "privacy.trackingprotection.socialtracking.enabled" = true;
              };
          ExtensionSettings = {
            "addon@darkreader.org" = {
              install_url = "https://addons.mozilla.org/firefox/downloads/latest/darkreader/latest.xpi";
              installation_mode = "normal_installed";
            };
            "uMatrix@raymondhill.net" = {
              install_url = "https://addons.mozilla.org/firefox/downloads/latest/umatrix/latest.xpi";
              installation_mode = "normal_installed";
            };
            "uBlock0@raymondhill.net" = {
              install_url = "https://addons.mozilla.org/firefox/downloads/latest/ublock-origin/latest.xpi";
              installation_mode = "force_installed";
            };
            "newtaboverride@agenedia.com" = {
              install_url = "https://addons.mozilla.org/firefox/downloads/latest/new-tab-override/latest.xpi";
              installation_mode = "normal_installed";
            };
          }
          // lib.optionalAttrs cfg.desktop-extras {
            "{446900e4-71c2-419f-a6a7-df9c091e268b}" = {
              install_url = "https://addons.mozilla.org/firefox/downloads/latest/bitwarden-password-manager/latest.xpi";
              installation_mode = "force_installed";
            };
          };
        };
      };
    };

    nix.nixPath = lib.mkIf (cfg.dev) [ "nixpkgs=${inputs.nixpkgs}" ];

    virtualisation.virtualbox.host.enable = cfg.vm;
    users.extraGroups.vboxusers.members = [ "${config.system.username}" ];

    services = {
      tumbler.enable = cfg.desktop;
      tor = {
        enable = cfg.tor;
        settings = {
          SOCKSPort = 9050;
          ControlPort = 9051;
        };
      };
      syncthing = {
        enable = cfg.desktop-extras;
        user = config.system.username;
        dataDir = "/home/${config.system.username}/Syncthing";
        configDir = "/home/${config.system.username}/.config/syncthing";
      };
    };

    systemd.user = lib.mkIf (cfg.desktop && config.modules.hyprland.enable) {
      services.apod-wallpaper = {
        wants = [ "network-online.target" ];
        after = [ "network-online.target" ];
        serviceConfig.Type = "oneshot";
        path = with pkgs; [
          bash
          which
          libnotify
          hyprland
          awww
        ];
        script = ''
          export REQUESTS_CA_BUNDLE=/etc/ssl/certs/ca-bundle.crt;
          ${inputs.apod-wallpaper.packages.${pkgs.stdenv.hostPlatform.system}.default}/bin/apod-wallpaper -m
        '';
      };
      timers.apod-wallpaper = {
        wantedBy = [ "default.target" ];
        wants = [ "network-online.target" ];
        after = [ "network-online.target" ];
        timerConfig = {
          OnCalendar = "*-*-* 07:15:00 ${config.time.timeZone}";
          Persistent = true;
          Unit = "apod-wallpaper.service";
        };
      };
    };
  };
}
