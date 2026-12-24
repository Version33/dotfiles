{

  flake.modules.nixos.homeserver = _: {
    networking = {
      hostName = "homeserver";

      # systemd-networkd itself comes from `base`
      useDHCP = false;

      # Enable nftables firewall
      nftables.enable = true;

      firewall = {
        enable = true;
        # SSH and Caddy web server ports
        allowedTCPPorts = [
          22
          80
          443
        ];
      };
    };

    # Network configuration for main interface
    systemd.network = {
      enable = true;
      networks."10-wan" = {
        matchConfig.Name = "enp*";
        networkConfig = {
          DHCP = "yes";
        };
      };
    };
  };

}
