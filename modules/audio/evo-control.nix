{ inputs, ... }:
{
  flake.modules.nixos.evo-control =
    {
      pkgs,
      config,
      lib,
      ...
    }:
    let
      evo-control-pkg = pkgs.rustPlatform.buildRustPackage {
        pname = "evo-control";
        version = "0.1.0";
        src = inputs.evo-control;

        cargoLock = {
          lockFile = inputs.evo-control + "/Cargo.lock";
        };

        nativeBuildInputs = with pkgs; [
          pkg-config
          makeWrapper
          copyDesktopItems
        ];

        buildInputs = with pkgs; [
          libGL
          wayland
          libxkbcommon
          fontconfig
          alsa-lib
        ];

        desktopItems = [
          (pkgs.makeDesktopItem {
            name = "evo-control";
            exec = "evo-control";
            icon = "evo-control";
            desktopName = "evo-control";
            comment = "Audient EVO 8 mixer control";
            categories = [
              "Audio"
              "AudioVideo"
              "Mixer"
            ];
            keywords = [
              "audio"
              "mixer"
              "EVO"
              "Audient"
            ];
            startupNotify = true;
          })
        ];

        postInstall = ''
          wrapProgram $out/bin/evo-control \
            --prefix LD_LIBRARY_PATH : ${
              lib.makeLibraryPath (
                with pkgs;
                [
                  wayland
                  libxkbcommon
                  libGL
                  fontconfig
                  alsa-lib
                ]
              )
            }

          mkdir -p $out/share/icons/hicolor/scalable/apps
          cp ${inputs.evo-control}/packaging/evo-control.svg $out/share/icons/hicolor/scalable/apps/evo-control.svg
        '';

        meta = with lib; {
          description = "GUI and CLI for the Audient EVO 8 USB audio interface";
          homepage = "https://github.com/briannadon/evo-control";
          license = with licenses; [
            mit
            asl20
          ];
          mainProgram = "evo-control";
          platforms = platforms.linux;
        };
      };

      evo-raw-kmod =
        pkgs.callPackage
          (
            {
              stdenv,
              kernel,
              kernelModuleMakeFlags,
            }:
            stdenv.mkDerivation {
              name = "evo_raw-${kernel.modDirVersion}";
              src = "${inputs.evo-control}/kmod";
              nativeBuildInputs = kernel.moduleBuildDependencies;
              # kernelModuleMakeFlags overrides cmd_sign with kmodigest, which emits
              # evo_raw.ko.cer on modules_install; the kernel-modules aggregator
              # requires that file for every out-of-tree module.
              makeFlags = kernelModuleMakeFlags ++ [
                "KDIR=${kernel.dev}/lib/modules/${kernel.modDirVersion}/build"
                "INSTALL_MOD_PATH=$(out)"
              ];
              preBuild = ''
                # Fix: LLVM=0 is invalid for kernel >=6.x; only set LLVM when Clang kernel
                sed -i '/^LLVM/s/?=.*/?=/' Makefile
                sed -i '/depmod/d' Makefile
              '';
              meta.platforms = lib.platforms.linux;
            }
          )
          {
            inherit (config.boot.kernelPackages) kernel kernelModuleMakeFlags;
          };

      # No device profile is forced, so you can switch on the fly:
      # pavucontrol -> Configuration tab, or
      # pactl set-card-profile <card> output:analog-stereo|pro-audio
      evo-wireplumber-config = pkgs.writeTextDir "50-evo-routing.conf" ''
        monitor.alsa.rules = [
          {
            matches = [{ "node.name" = "alsa_output.usb-Audient_EVO8-*" }]
            actions = {
              update-props = {
                session.suspend-timeout-seconds = 0
              }
            }
          }
          {
            matches = [{ "node.name" = "alsa_input.usb-Audient_EVO8-*" }]
            actions = {
              update-props = {
                session.suspend-timeout-seconds = 0
              }
            }
          }
        ]
      '';

    in
    {
      environment = {
        systemPackages = [ evo-control-pkg ];
        etc = {
          "wireplumber/wireplumber.conf.d/50-evo-routing.conf".source =
            "${evo-wireplumber-config}/50-evo-routing.conf";
          "evo-control/presets/main.toml".text = ''
            schema = 1
            output_volume_db = [-12.0, -96.0]
            input_gain_db = [34.0, -8.0, -8.0, -8.0]
            phantom = [true, false, false, false]
            input_mute = [false, false, false, false]
            output_mute = false
            mixer = [[-34.0, -34.0, -128.0, -128.0], [-128.0, -128.0, -128.0, -128.0], [-128.0, -128.0, -128.0, -128.0], [-128.0, -128.0, -128.0, -128.0], [-10.0, -128.0, -128.0, -128.0], [-128.0, -10.0, -128.0, -128.0], [-128.0, -128.0, -128.0, -128.0], [-128.0, -128.0, -128.0, -128.0], [-128.0, -128.0, -128.0, -128.0], [-128.0, -128.0, -128.0, -128.0]]
          '';
        };
      };

      boot = {
        extraModulePackages = [ evo-raw-kmod ];
        kernelModules = [ "evo_raw" ];
      };

      services.udev.extraRules = ''
        # Audient Evo 8: raw USB access for the audio group
        SUBSYSTEM=="usb", ENV{ID_VENDOR_ID}=="2708", ENV{ID_MODEL_ID}=="0007", MODE="0660", GROUP="audio"

        # evo-control: grant audio group access to /dev/evo8
        ACTION=="add", SUBSYSTEM=="misc", KERNEL=="evo8", MODE="0660", GROUP="audio", TAG+="systemd", ENV{SYSTEMD_USER_WANTS}="evo-control-preset.service"
      '';

      # Seeds from system defaults only if absent; a user-saved "main" preset
      # (GUI or `evo-control preset save main`) is left alone after that.
      systemd.user.services.evo-control-preset = {
        description = "Load EVO 8 mixer preset on login";
        wantedBy = [ "default.target" ];
        serviceConfig = {
          Type = "oneshot";
          TimeoutStartSec = 5;
          ExecStart = toString (
            pkgs.writeShellScript "evo-control-preset" ''
              dir="$HOME/.config/evo-control/presets"
              file="$dir/main.toml"
              mkdir -p "$dir"
              if [ ! -f "$file" ]; then
                cp /etc/evo-control/presets/main.toml "$file"
              fi
              ${evo-control-pkg}/bin/evo-control preset load main || true
            ''
          );
        };
      };
    };
}
