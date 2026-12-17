{
  imports = [ ./hardware.nix ];

  system.github-trusted = false;
  modules = {
    agentmemory-client.enable = true;
    arion = {
      enable = true;
      rewrite-bip = true;
    };
    epson-wf2630.enable = true;
    hyprland = {
      enable = true;
      monitors = [
        "eDP-1,highrr,0x0,1"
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
    ice-connect.enable = true;
    toggle-refresh.enable = true;
  };
}
