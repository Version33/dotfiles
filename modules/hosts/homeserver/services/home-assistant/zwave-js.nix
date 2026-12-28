{

  flake.modules.nixos.homeserver =
    { pkgs, ... }:
    let
      # WORKAROUND(zwave-js-server-node26): build breaks under the default Node 26 — see WORKAROUNDS.md
      zwave-js-server = pkgs.zwave-js-server.override {
        buildNpmPackage = pkgs.buildNpmPackage.override { nodejs = pkgs.nodejs_24; };
      };
    in
    {
      systemd.services.zwave-js-server = {
        description = "Z-Wave JS Server";
        wantedBy = [ "multi-user.target" ];
        after = [ "network.target" ];
        serviceConfig = {
          ExecStart = "${zwave-js-server}/bin/zwave-server /dev/serial/by-id/usb-Zooz_800_Z-Wave_Stick_533D004242-if00 --port 3000";
          Restart = "on-failure";
          User = "zwave";
          Group = "dialout";
          StateDirectory = "zwave-js";
          WorkingDirectory = "/var/lib/zwave-js";
        };
      };

      users.users.zwave = {
        isSystemUser = true;
        group = "dialout";
      };
    };

}
