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
      "ssh/keys/personal.pub".text =
        "ssh-rsa AAAAB3NzaC1yc2EAAAADAQABAAACAQCoenlfVoSZX8BDo+7ANs4p6LfPuOv+MQT9LC6/KLGBlMBGJ+FTdc+/86pkiHiEfMhuSNehA/Rxq9KT/J8CItvLc5a1nHlKnwcyn76xl7G8zVC4PCaODlCtrz7DWx04Q1KTn2CZChgFSlikgZeDsKBT+mTnMjdFkpZ6ottXvMC/Dwtj4QvcVlggtYia9XJN4ycLMdfokdwSeS66JHRfxJeCS4WlglqRVbrd5WUglyqjeypof1JL7JCPtjUXCd7mIhcujIKPkt53SbrVBZshyI1GRaXcFXEshDiOo1ks9r0ufGroNIy8QXI7GPtMO6hcH8o8euV94UW7mdWElOyvKgPzRBdzdCNk8hadFrmwqf8DK4rf2/kDAtHoxvLDS4qEF0tV/CIj3fZQYme99oajA87HjsJR0qUg5x3QWHn90cQZv6KDik6d5EMdoUYQoOOO/76wXI/VMiRshl2z47Lc+pCCrjVQl5952kixL1/35XnTJXgwwc0a4bl2UjxLypzr4c5Gi9TeOuDeDK02t9ABLiRSaXvrYcKjKFzP2jMuUjbF9ew3Qk/k3DwiO0p/g15fo2dxJMcfjTFsp8f49r930axrXcjVmA6Wra9keft9Nk9l0KF3P4E2+y6W9QoZTiHoPbj0sBAhrUrpZemr3eidGTaSl8d8Udnemt5B7OnYCSUHsw==";
      "ssh/keys/work.pub".text =
        "ssh-ed25519 AAAAC3NzaC1lZDI1NTE5AAAAINsd4QnjyGn6NRG0Tf1WN7HjSDJERNGpAwpM0mlN8/eX";
    };

    programs.ssh = {
      extraConfig = ''
        Include ${config.age.secrets.ssh-config.path}

        Host github.com
          IdentitiesOnly yes
          IdentityFile /etc/ssh/keys/personal.pub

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
