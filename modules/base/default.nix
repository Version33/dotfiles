{ config, ... }:
{
  # What every host gets. The other modules in this folder are picked per
  # host: the desktop and the server differ on them.
  flake.modules.nixos.base.imports = with config.flake.modules.nixos; [
    nix-settings
    nixpkgs
    locale
    networking
    firewall
  ];
}
