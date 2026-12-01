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
  };

  config = lib.mkIf cfg.enable {
    age.secrets.workmode-credentials = {
      file = cfg.credentials-file;
      owner = config.system.username;
      mode = "0400";
    };
  };
}
