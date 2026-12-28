{

  flake.modules.nixos.homeserver = _: {
    networking = {
      hostName = "homeserver";

      # systemd-networkd itself comes from `base`
      useDHCP = false;

      # Enable nftables firewall
      nftables.enable = true;
    };

    # Network configuration for main interface
    systemd.network.networks."10-wan" = {
      matchConfig.Name = "enp*";
      networkConfig = {
        DHCP = "yes";
      };
    };
  };

}
