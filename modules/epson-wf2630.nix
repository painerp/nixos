{
  config,
  lib,
  pkgs,
  ...
}:

let
  cfg = config.modules.epson-wf2630;
  model = "epson-inkjet-printer-escpr/Epson-WF-2630_Series-epson-escpr-en.ppd";
in
{
  options.modules.epson-wf2630 = {
    enable = lib.mkOption {
      type = lib.types.bool;
      default = false;
    };
  };

  config = lib.mkIf cfg.enable {
    services = {
      # resolves the dnssd uri, the printer has no fixed ip
      avahi.enable = true;
      printing = {
        enable = true;
        drivers = [ pkgs.epson-escpr ];
      };
    };

    hardware = {
      printers = {
        ensurePrinters = [
          {
            name = "WF-2630";
            deviceUri = "dnssd://EPSON%20WF-2630%20Series._pdl-datastream._tcp.local/";
            inherit model;
          }
          {
            name = "WF-2630-USB";
            deviceUri = "usb://EPSON/WF-2630%20Series";
            inherit model;
          }
        ];
        ensureDefaultPrinter = "WF-2630";
      };
      sane.enable = true;
    };

    # epson2 scanner autodiscovery broadcasts to udp 3289, the unicast replies match no conntrack entry
    networking.firewall.extraCommands = "iptables -A nixos-fw -p udp --sport 3289 -j nixos-fw-accept";

    environment.systemPackages = [ pkgs.simple-scan ];
    users.users.${config.system.username}.extraGroups = [
      "scanner"
      "lp"
    ];
  };
}
