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
