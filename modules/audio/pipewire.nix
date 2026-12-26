{

  flake.modules.nixos.pipewire =
    { pkgs, ... }:
    {
      # Enable sound with pipewire.
      services.pulseaudio.enable = false;
      security.rtkit.enable = true;

      # Realtime scheduling and locked memory for members of `audio`.
      security.pam.loginLimits = [
        {
          domain = "@audio";
          item = "memlock";
          type = "-";
          value = "unlimited";
        }
        {
          domain = "@audio";
          item = "rtprio";
          type = "-";
          value = "99";
        }
        {
          domain = "@audio";
          item = "nice";
          type = "-";
          value = "-19";
        }
      ];
      services.pipewire = {
        enable = true;
        alsa.enable = true;
        alsa.support32Bit = true;
        pulse.enable = true;
        wireplumber.enable = true;

        # Low-latency quantum (128-256) for gaming; needs a fast CPU to avoid xruns.
        extraConfig.pipewire."92-low-latency" = {
          "context.properties" = {
            "default.clock.quantum" = 128;
            "default.clock.min-quantum" = 128;
            "default.clock.max-quantum" = 256;
          };
        };
      };

      environment.systemPackages = with pkgs; [
        pamixer
        pavucontrol
        pipewire.jack # `pw-jack <app>` for JACK-only clients
      ];
    };

}
