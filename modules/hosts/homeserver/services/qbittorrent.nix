{

  flake.modules.nixos.homeserver = _: {
    # QBitTorrent - Torrent client with web UI
    services.qbittorrent = {
      enable = true;
      # Web UI runs on port 8080 by default
      openFirewall = true;

      # Run as a specific user
      user = "qbittorrent";
      group = "media"; # Use the media group created by nixarr
    };

    # Create qbittorrent user
    users.users.qbittorrent = {
      isSystemUser = true;
      group = "media";
      home = "/var/lib/qbittorrent";
      createHome = true;
    };

    systemd.services.qbittorrent = {
      requires = [ "wg-quick-protonvpn.service" ];
      after = [ "wg-quick-protonvpn.service" ];
      serviceConfig = {
        UMask = "0002";
        BindToDevice = "protonvpn";
      };
    };

    # Firewall configuration for local network access
    networking.firewall.interfaces."enp0s31f6".allowedTCPPorts = [
      8080 # qBittorrent Web UI
    ];
  };

}
