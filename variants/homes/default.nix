{
  config,
  inputs,
  lib,
  pkgs,
  pkgs-unstable,
  osConfig,
  ...
}:

let
  theme = {
    name = "adw-gtk3-dark";
    package = pkgs.adw-gtk3;
  };
  cursor-theme = {
    name = "phinger-cursors-dark";
    size = 24;
    package = pkgs.phinger-cursors;
  };
  icon-theme = {
    name = "Papirus";
    package = pkgs.papirus-icon-theme;
  };
  pkg-config = osConfig.modules.packages;
in
{
  imports =
    [ ]
    ++ (
      if (osConfig.modules.hyprland.enable) then
        [
          ./hyprland
          ./mime.nix
          ./noctalia
          ./thunar.nix
          ./wayle.nix
        ]
        ++ lib.optionals osConfig.modules.workmode.enable [ ./workmode.nix ]
        ++ lib.optionals osConfig.modules.hyprland.wayle.enable [
          ./hypridle.nix
          ./hyprlock.nix
          ./rofi
          ./wlogout
        ]
      else
        [ ]
    );

  programs = {
    git = lib.mkIf (pkg-config.dev) {
      enable = true;
      settings = {
        user = {
          name = "painerp";
          email = "8081128+painerp@users.noreply.github.com";
          signingkey = "ssh-ed25519 AAAAC3NzaC1lZDI1NTE5AAAAIA8WjFpatV6S8tA1LOFIADSv0QLxiIZNjyqhN7gmZCd1";
        };
        commit.gpgsign = true;
        tag.gpgSign = true;
        gpg.format = "ssh";
        gpg.ssh.allowedSignersFile = "${pkgs.writeText "allowed-signers" "${config.programs.git.settings.user.email} ${config.programs.git.settings.user.signingkey}"}";
      };
    };
    vscodium = lib.mkIf (pkg-config.dev) {
      enable = true;
      profiles.default.extensions = with pkgs-unstable.vscode-extensions; [
        jnoortheen.nix-ide
        ms-python.python
        github.copilot
        github.copilot-chat
        tailscale.vscode-tailscale
      ];
    };
    mangohud = lib.mkIf (pkg-config.gaming) {
      enable = true;
      settings = {
        cpu_temp = true;
        gpu_temp = true;
        vram = true;
        frame_timing = true;
      };
    };
    fzf.enable = true;
    zoxide.enable = true;
    bash.enable = true;
    fish.enable = true;
    direnv = {
      enable = true;
      nix-direnv.enable = true;
    };
  };

  services = {
    kdeconnect = lib.mkIf (pkg-config.desktop-extras) {
      enable = true;
      indicator = true;
    };
    nextcloud-client = lib.mkIf (pkg-config.desktop-extras) {
      enable = true;
      startInBackground = true;
    };
    easyeffects.enable = osConfig.modules.pipewire.easyeffects.enable;
  };

  gtk = {
    enable = true;
    cursorTheme = cursor-theme;
    iconTheme = icon-theme;
    theme.name = theme.name;
    gtk3.extraConfig.gtk-application-prefer-dark-theme = true;
  };

  qt = {
    enable = true;
    platformTheme.name = "gtk3";
    style.name = "adwaita-dark";
  };

  home = {
    packages = with pkgs; [
      cantarell-fonts
      font-awesome
      theme.package
      cursor-theme.package
      icon-theme.package
      papirus-folders
    ];
    pointerCursor = cursor-theme // {
      enable = true;
      gtk.enable = true;
    };
    stateVersion = "26.11";
  };
}
