{
  config,
  secrets,
  ...
}:

{
  imports = [ ./hardware.nix ];

  age.secrets.deepseek-api-key = {
    file = secrets.dev-deepseek-api-key;
    owner = config.system.username;
    mode = "0400";
  };

  system = {
    latest-kernel = true;
    github-trusted = false;
  };
  modules = {
    workmode = {
      enable = true;
      credentials-file = secrets.dev-workmode-credentials;
      attendance-writes = true;
      tailnet.enable = true;
      bitwarden.enable = true;
      mail = {
        enable = true;
        token-file = secrets.dev-workmode-mailflow-token;
      };
    };
    agentmemory-client.enable = true;
    ssh-client.enable = true;
    arion = {
      enable = true;
      rewrite-bip = true;
    };
    hyprland = {
      enable = true;
      monitors = [
        "eDP-1,highrr,0x0,1.5"
        ",preferred,auto,1,mirror,eDP-1"
      ];
      workspaces."6".openWhenEmpty = "bitwarden";
      wayle = {
        main-monitor = "eDP-1";
      };
    };
    packages.full = true;
    nfs.mounts = {
      "/mnt/media" = "media";
      "/mnt/unknown" = "unknown";
    };
  };
  cpkgs = {
    tsmusicbot-cookies.enable = true;
    ice-connect.enable = true;
    toggle-refresh = {
      enable = true;
      scale = "1.5";
    };
  };
}
