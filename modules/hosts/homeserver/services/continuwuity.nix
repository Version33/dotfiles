{

  flake.modules.nixos.homeserver = _: {
    # Continuwuity - community-driven Matrix homeserver (Rust, fork of conduwuit/Conduit)
    # Documentation: https://continuwuity.org

    services.matrix-continuwuity = {
      enable = true;

      settings.global = {
        # Bind only on localhost; Caddy handles TLS termination
        address = [
          "127.0.0.1"
          "::1"
        ];
        port = [ 6167 ];

        # The Matrix server_name that appears in user IDs: @user:versionthirtythr.ee
        server_name = "versionthirtythr.ee";

        # Only needed (temporarily) to register a new account.
        allow_registration = false;

        trusted_servers = [ "matrix.org" ];
      };
    };

    # Caddy reverse proxy - clients and federation both via versionthirtythr.ee
    services.caddy.virtualHosts = {
      "versionthirtythr.ee" = {
        extraConfig = ''
          reverse_proxy /_matrix/* http://localhost:6167
        '';
      };

      # Federation: remote servers connect on port 8448
      "versionthirtythr.ee:8448" = {
        extraConfig = ''
          reverse_proxy /_matrix/* http://localhost:6167
        '';
      };
    };

    networking.firewall.allowedTCPPorts = [
      8448 # Matrix federation
    ];
  };

}
