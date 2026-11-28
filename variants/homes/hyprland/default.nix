{ osConfig, ... }:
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
  };
  services.awww.enable = true;
  services.hyprpolkitagent.enable = !osConfig.modules.hyprland.noctalia.enable;
}
