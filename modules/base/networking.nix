{
  flake.modules.nixos.networking = {
    # systemd-networkd owns L3 on every link (DHCP, RA, routes) through the
    # stock 99-*-dhcp units; wired gets metric 1024, WiFi 1025. It is also
    # the only non-NetworkManager source DMS reads wired state from.
    networking.useNetworkd = true;
  };
}
