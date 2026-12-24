{

  flake.modules.nixos.rgb = _: {
    # Installs OpenRGB, its udev rules and the daemon
    services.hardware.openrgb.enable = true;
  };

}
