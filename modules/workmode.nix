{
  config,
  lib,
  ...
}:

let
  cfg = config.modules.workmode;
in
{
  options.modules.workmode = {
    enable = lib.mkOption {
      type = lib.types.bool;
      default = false;
    };
    region = lib.mkOption {
      type = lib.types.str;
      default = "eu";
    };
    daily-hours = lib.mkOption {
      type = lib.types.number;
      default = 8;
    };
    weekly-hours = lib.mkOption {
      type = lib.types.number;
      default = 40;
    };
    workdays = lib.mkOption {
      type = lib.types.listOf lib.types.str;
      default = [
        "mon"
        "tue"
        "wed"
        "thu"
        "fri"
      ];
    };
    start-pages = lib.mkOption {
      type = lib.types.listOf lib.types.str;
      default = [ "https://cliq.zoho.eu" ];
    };
    poll-interval = lib.mkOption {
      type = lib.types.int;
      default = 60;
    };
    profile-dir = lib.mkOption {
      type = lib.types.str;
      default = "/home/${config.system.username}/.librewolf/workmode";
    };
    credentials-file = lib.mkOption {
      type = lib.types.path;
      description = "Encrypted TOML with client_id, client_secret and refresh_token.";
    };
    presence-messages = lib.mkOption {
      type = lib.types.attrsOf lib.types.str;
      default = {
        available = "Verfügbar";
        busy = "Bei der Arbeit";
        away = "Abwesend";
        dnd = "Nicht stören";
        invisible = "Unsichtbar";
      };
      description = "Cliq status message used for each presence code.";
    };
    attendance-writes = lib.mkOption {
      type = lib.types.bool;
      default = false;
      description = "Allow real Zoho check-in and check-out.";
    };
    mail = {
      enable = lib.mkOption {
        type = lib.types.bool;
        default = false;
      };
      url = lib.mkOption {
        type = lib.types.str;
        default = "https://mailflow.local.${config.server.base-domain}";
      };
      token-file = lib.mkOption {
        type = lib.types.path;
        description = "Encrypted mailflow API token with read scope.";
      };
      count = lib.mkOption {
        type = lib.types.bool;
        default = true;
      };
      notify = lib.mkOption {
        type = lib.types.bool;
        default = true;
      };
    };
  };

  config = lib.mkIf cfg.enable {
    age.secrets.workmode-credentials = {
      file = cfg.credentials-file;
      owner = config.system.username;
      mode = "0400";
    };
    age.secrets.workmode-mailflow-token = lib.mkIf cfg.mail.enable {
      file = cfg.mail.token-file;
      owner = config.system.username;
      mode = "0400";
    };
  };
}
