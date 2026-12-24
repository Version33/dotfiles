{

  flake.modules.nixos.homeserver =
    {
      config,
      lib,
      ...
    }:
    {
      networking.firewall.interfaces."enp0s31f6".allowedTCPPorts = [ 8123 ];
      services.home-assistant = {
        enable = true;
        extraComponents = [
          "met"
          "esphome"
          "zwave_js"
          "isal"
          "radio_browser"
          "mqtt"
          "sun"
          "mobile_app"
          "bluetooth"
          "lg_thinq"
        ];
        config = {
          default_config = { };
          # Load what the HA UI editors write, so automations/scenes/scripts
          # can be managed in HA rather than in this repo.
          "automation ui" = "!include automations.yaml";
          "scene ui" = "!include scenes.yaml";
          "script ui" = "!include scripts.yaml";
          http = {
            server_host = "0.0.0.0";
            server_port = 8123;
            trusted_proxies = [ "127.0.0.1" ];
            use_x_forwarded_for = true;
          };
          advanced = {
            channel = 11;
            pan_id = 6754;
            ext_pan_id = "00124b0030dd86a9";
            network_key = [
              1
              3
              5
              7
              9
              11
              13
              15
              0
              2
              4
              6
              8
              10
              12
              13
            ];
          };
        };
      };

      # HA refuses to start if an !include target is missing.
      systemd.tmpfiles.rules = [
        "f ${config.services.home-assistant.configDir}/automations.yaml 0644 hass hass"
        "f ${config.services.home-assistant.configDir}/scenes.yaml 0644 hass hass"
        "f ${config.services.home-assistant.configDir}/scripts.yaml 0644 hass hass"
      ];

      users.users.hass = lib.mkIf config.services.home-assistant.enable {
        extraGroups = [ "dialout" ];
      };

      services.caddy.virtualHosts = {
        "hass.versionthirtythr.ee" = {
          extraConfig = ''
            reverse_proxy http://localhost:8123
          '';
        };
      };
    };

}
