{

  flake.modules.nixos.homeserver = _: {
    # Nixarr configuration for *arr apps
    # Documentation: https://nixarr.com

    nixarr = {
      enable = true;

      # Media management directory structure
      # All media will be stored under /mnt/bigdisk/nixarr
      mediaDir = "/mnt/bigdisk/nixarr";

      # VPN configuration (optional - configure if you want to route traffic through VPN)
      # vpn = {
      #   enable = true;
      #   wgConf = "/path/to/wireguard.conf";
      # };

      # Jellyfin - Media Server
      jellyfin = {
        enable = true;
      };

      # Radarr - Movie management
      radarr = {
        enable = true;
      };

      # Sonarr - TV show management
      sonarr = {
        enable = true;
      };

      # Prowlarr - Indexer management
      prowlarr = {
        enable = true;
      };

      # Seerr - Request management for Jellyfin
      seerr = {
        enable = true;
      };

      # lidarr = {
      #   enable = true;
      #   # Lidarr runs on port 8686 by default
      # };

      # readarr = {
      #   enable = true;
      #   # Readarr runs on port 8787 by default
      # };

      bazarr = {
        enable = true;
        # Bazarr runs on port 6767 by default
      };
    };

    # Add jellyfin user to video group for hardware acceleration
    systemd.services.jellyfin.serviceConfig.SupplementaryGroups = [ "video" ];

    # Setgid media-group roots. The services create group-writable files on
    # their own (UMask 0002); the Z lines repair media copied in by hand.
    # `~` keeps setgid to directories and never adds execute bits to files;
    # `-` leaves ownership alone.
    systemd.tmpfiles.rules = [
      "d /mnt/bigdisk/nixarr 2775 root media - -"
      "Z /mnt/bigdisk/nixarr ~2775 - media - -"
      "d /mnt/bigdisk/qbittorrent 2775 root media - -"
      "Z /mnt/bigdisk/qbittorrent ~2775 - media - -"
    ];

    # Caddy reverse proxy configuration
    services.caddy.virtualHosts = {
      "jellyfin.versionthirtythr.ee" = {
        extraConfig = ''
          reverse_proxy http://localhost:8096
        '';
      };

      "seerr.versionthirtythr.ee" = {
        extraConfig = ''
          reverse_proxy http://localhost:5055
        '';
      };
    };

    homeserver.lanTCPPorts = [
      8096 # Jellyfin
      5055 # Jellyseerr
      7878 # Radarr
      8989 # Sonarr
      9696 # Prowlarr
      6767 # Bazarr
    ];
  };

}
