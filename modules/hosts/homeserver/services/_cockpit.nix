{

  flake.modules.nixos.homeserver =
    { lib, ... }:
    {
      services.cockpit = {
        enable = true;
        port = 9090;
        settings = {
          WebService = {
            AllowUnencrypted = true;
            Origins = lib.mkForce "http://cockpit.local:8080 http://cockpit.local http://localhost:9090 http://192.168.1.83:9090";
          };
        };
      };

      # Firewall configuration for local network access
      homeserver.lanTCPPorts = [
        9090 # Cockpit Web UI
      ];
    };

}
