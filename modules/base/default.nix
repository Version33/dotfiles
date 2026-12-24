{ config, ... }:
{
  # What every host gets.
  flake.modules.nixos.base.imports = with config.flake.modules.nixos; [
    nix-settings
    nixpkgs
    nh
    bootloader
    kernel
    locale
    networking
    dns
    firewall
    open-ssh
    security
    services
    fish
    cli-tools
  ];
}
