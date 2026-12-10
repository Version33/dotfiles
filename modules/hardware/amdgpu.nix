{

  flake.modules.nixos.amdgpu =
    {
      config,
      lib,
      pkgs,
      ...
    }:
    {
      # Load AMD GPU driver for Xorg and Wayland
      services.xserver.videoDrivers = [ "amdgpu" ];

      hardware.amdgpu = {
        # https://search.nixos.org/options?channel=unstable&query=hardware.amdgpu
        overdrive.enable = true; # exposes voltage/clock offsets to LACT

        # Enable OpenCL (for compute tasks)
        # opencl.enable = true;
      };

      # LACT: GPU monitoring/configuration daemon. Settings are declarative, so
      # the GUI can read but not save; edit here instead.
      services.lact = {
        enable = true;
        settings = {
          version = 7;
          daemon = {
            log_level = "info";
            admin_group = "wheel";
            disable_clocks_cleanup = false;
          };
          apply_settings_timer = 5;
          gpus = {
            # RX 9070 XT (XFX)
            "1002:7550-1EAE:8811-0000:03:00.0" = {
              # Default 304 W. Hardware max is 374 W with overdrive.
              power_cap = 340.0;
              # mV, range -200..0. -100 passed benchmarks but caused a GPU
              # reset and artifacts in Deadlock within 30 min.
              voltage_offset = -50;
              fan_control_enabled = true;
              fan_control_settings = {
                mode = "curve";
                temperature_key = "junction";
                interval_ms = 500;
                curve = {
                  "50" = 0.2;
                  "60" = 0.32;
                  "70" = 0.45;
                  "80" = 0.62;
                  "90" = 1.0;
                };
              };
            };
          };
        };
      };

      # LACT reads the fan curve as a map with integer keys, but Nix attribute
      # names are strings and get quoted in the generated YAML, which makes the
      # daemon refuse the whole config. Unquote integer keys.
      environment.etc."lact/config.yaml".source = lib.mkForce (
        pkgs.runCommand "lact-config.yaml"
          {
            src = (pkgs.formats.yaml { }).generate "lact-config-quoted.yaml" config.services.lact.settings;
          }
          ''
            sed -E "s/^( *)'(-?[0-9]+)':/\1\2:/" "$src" > "$out"
          ''
      );

      # Add ROCm for AI/ML workloads
      # systemd.tmpfiles.rules = [
      #   "L+    /opt/rocm/hip   -    -    -     -    ${pkgs.rocmPackages.clr}"
      # ];

      # # Make ROCm accessible to all users (using hardware.graphics, not deprecated hardware.opengl)
      # hardware.graphics.extraPackages = with pkgs; [
      #   rocmPackages.clr.icd
      #   rocmPackages.clr
      #   rocmPackages.rocm-runtime
      #   libdrm
      # ];
    };

}
