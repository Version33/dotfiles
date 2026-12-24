{

  flake.modules.nixos.homeserver =
    { pkgs, ... }:
    {

      networking.firewall.interfaces."enp0s31f6".allowedTCPPorts = [ 8081 ];

      services = {
        zigbee2mqtt = {
          enable = true;
          settings = {
            mqtt = {
              base_topic = "zigbee2mqtt";
              server = "mqtt://localhost:1883";
            };
            serial = {
              port = "/dev/serial/by-id/usb-ITead_Sonoff_Zigbee_3.0_USB_Dongle_Plus_922c6889026bef11baba99adc169b110-if00-port0";
              adapter = "zstack";
            };
            frontend = {
              enabled = true;
              port = 8081;
              host = "0.0.0.0";
            };
            homeassistant.enabled = true;
          };
        };

        mosquitto = {
          enable = true;
          listeners = [
            {
              address = "127.0.0.1";
              port = 1883;
              acl = [ "pattern readwrite #" ];
              omitPasswordAuth = true;
              settings.allow_anonymous = true;
            }
          ];
        };
      };
    };

}
