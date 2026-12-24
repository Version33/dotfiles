{

  flake.modules.nixos.homeserver =
    { pkgs, ... }:
    {
      # Proton VPN WireGuard Configuration

      networking.wg-quick.interfaces = {
        protonvpn = {
          autostart = true;

          privateKeyFile = "/root/secrets/protonvpn-private.key";

          address = [ "10.2.0.2/32" ];

          table = "51820";

          peers = [
            {
              # US-AZ#101
              publicKey = "qDJgY2K+GtC/geqxLN2ZO61LHlwENsMpapC1eGF21mM=";

              endpoint = "193.37.254.66:51820";

              allowedIPs = [ "0.0.0.0/0" ];

              persistentKeepalive = 25;
            }
          ];

          postUp = ''
            ${pkgs.iproute2}/bin/ip rule add from 10.2.0.2 table 51820 || true
          '';

          preDown = ''
            ${pkgs.iproute2}/bin/ip rule del from 10.2.0.2 table 51820 || true
          '';
        };
      };

      # Optional: Add a script to check VPN and qbittorrent status
      environment.systemPackages = with pkgs; [
        wireguard-tools
        (pkgs.writeScriptBin "vpn-status" ''
          #!${pkgs.bash}/bin/bash
          echo "=== VPN Status ==="
          ${pkgs.wireguard-tools}/bin/wg show protonvpn
          echo ""
          echo "=== QBitTorrent IP (should be VPN IP) ==="
          ${pkgs.curl}/bin/curl -s --interface protonvpn https://icanhazip.com
          echo ""
          echo "=== QBitTorrent Service Status ==="
          ${pkgs.systemd}/bin/systemctl status qbittorrent --no-pager -l
        '')
      ];
    };

}
