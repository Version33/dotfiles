{

  flake.modules.nixos.homeserver =
    { config, lib, ... }:
    {
      options.homeserver.lanTCPPorts = lib.mkOption {
        type = lib.types.listOf lib.types.port;
        default = [ ];
        description = "TCP ports reachable from the LAN only, not from the VPN or other interfaces.";
      };

      config = {
        networking = {
          hostName = "homeserver";

          # systemd-networkd itself comes from `base`
          useDHCP = false;

          # Enable nftables firewall
          nftables.enable = true;

          # The one place the LAN interface is named.
          firewall.interfaces.enp0s31f6.allowedTCPPorts = config.homeserver.lanTCPPorts;
        };

        # Network configuration for main interface
        systemd.network.networks."10-wan" = {
          matchConfig.Name = "enp*";
          networkConfig = {
            DHCP = "yes";
          };
        };
      };
    };

}
