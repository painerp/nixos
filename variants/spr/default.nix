{ secrets, ... }:

{
  imports = [ ./hardware.nix ];

  modules = {
    arion = {
      enable = true;
      backend = "podman";
      registry-login = true;
    };
    attic-builder = {
      enable = true;
      max-memory-per-worker = 8192;
    };
  };

  server = {
    subdomain = "local";
    forgejo-runner = {
      enable = true;
      version = "13.3.0";
      config-file = secrets.spr-forgejo-runner-yml;
    };
    renovate = {
      enable = true;
      platform = "forgejo";
      ssh = true;
      timer = "1h";
      env-file = secrets.spr-renovate-env;
    };
    monitoring.alloy.enable = true;
    watchtower = {
      enable = true;
      only-label = true;
      include-stopped = true;
    };
  };
}
