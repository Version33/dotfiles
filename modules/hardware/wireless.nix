{
  flake.modules.nixos.wireless = {
    # Firmware required for MediaTek MT7925 WiFi/BT chip
    hardware.enableRedistributableFirmware = true;

    # Association only; networkd does the rest. iwd needs the MT7925 driver
    # loaded: DMS aborts its whole network backend (wired included) when
    # iwd is on the bus without a device.
    networking.wireless.iwd = {
      enable = true;
      settings.Scan.DisablePeriodicScan = true;
    };
  };
}
