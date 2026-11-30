{ options, osConfig, ... }:
{
  imports = [
    ./binds.nix
    ./execs.nix
    ./general.nix
    ./monitors.nix
    ./rules.nix
  ];

  wayland.windowManager.hyprland = {
    enable = true;
    package = null;
    portalPackage = null;
    # lets the noctalia user service find its logind session
    systemd.variables = options.wayland.windowManager.hyprland.systemd.variables.default ++ [
      "XDG_SESSION_ID"
    ];
  };
  services.awww.enable = true;
  services.hyprpolkitagent.enable = !osConfig.modules.hyprland.noctalia.enable;
}
