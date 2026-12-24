{ config, ... }:
{
  # Graphical session: niri + DMS, theming and everyday GUI apps.
  flake.modules.nixos.desktop.imports = with config.flake.modules.nixos; [
    niri-session
    theme
    dms
    fonts
    graphics
    firefox
    nautilus
    mpv
    desktop-apps
  ];
}
