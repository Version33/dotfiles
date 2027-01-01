{ inputs, config, ... }:
{
  flake.nixosConfigurations.k0or = inputs.nixpkgs.lib.nixosSystem {
    modules = [
      # Immutable on disk (chattr +i), so it stays at the repo root.
      ../../../hardware-configuration.nix
    ]
    ++ (with config.flake.modules.nixos; [
      # Aggregates (modules/<name>/default.nix)
      base

      # Rest of modules/base
      nh
      bootloader
      kernel
      dns
      open-ssh
      security
      services
      fish
      cli-tools
      desktop
      audio
      gaming
      dev

      # Single features
      printing
      cli-extras
      instantcli # gpg agent with a Qt pinentry
      freenet
      ajax # local LLM, started by hand
      tailscale
      vm

      # Hardware in or attached to this machine
      secure-boot
      bluetooth
      wireless
      usb
      keyboard
      mouse
      tablet
      rgb

      users-vee
      users-angel

      # Host facts; every file in this folder writes to this name.
      k0or
    ]);
  };

  flake.modules.nixos.k0or = {
    networking.hostName = "k0or";
    system.stateVersion = "25.05";

    # Concurrent derivations; each still gets all 32 threads (cores = 0).
    nix.settings.max-jobs = 8;
  };
}
