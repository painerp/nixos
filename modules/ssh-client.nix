{
  config,
  lib,
  inputs,
  secrets,
  ...
}:

let
  cfg = config.modules.ssh-client;
in
{
  options.modules.ssh-client = {
    enable = lib.mkOption {
      type = lib.types.bool;
      default = false;
    };
  };

  config = lib.mkIf cfg.enable {
    # ssh aborts on an included file owned by another user, so it must stay root-owned and world-readable
    age.secrets.ssh-config = {
      file = secrets.dev-ssh-config;
      mode = "0444";
    };

    environment.etc = {
      "ssh/keys/servers.pub".text = inputs.nixos-private.common.ssh-key;
      "ssh/keys/work.pub".text =
        "ssh-ed25519 AAAAC3NzaC1lZDI1NTE5AAAAINsd4QnjyGn6NRG0Tf1WN7HjSDJERNGpAwpM0mlN8/eX";
    };

    programs.ssh = {
      extraConfig = ''
        Include ${config.age.secrets.ssh-config.path}

        Host nix* !nixdev* !nixvault*
          IdentitiesOnly yes
          IdentityFile /etc/ssh/keys/servers.pub
      '';
      knownHosts = {
        nixdev.publicKey = "ssh-ed25519 AAAAC3NzaC1lZDI1NTE5AAAAINhOCXTkgtivgQKAJWtSTBprr+kqh6a/guHMtK8BmLHW";
        nixvault.publicKey = "ssh-ed25519 AAAAC3NzaC1lZDI1NTE5AAAAIGeG/QG54oGp7n6VGXiI90TVyRm+LCXBGv6zbwqoMTF0";
      };
    };
  };
}
