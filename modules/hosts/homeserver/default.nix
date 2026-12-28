{ inputs, config, ... }:
{
  # Remote box; built here and pushed with deploy-rs (see ./deploy.nix).
  flake.nixosConfigurations.homeserver = inputs.nixpkgs.lib.nixosSystem {
    modules = [
      ./_hardware.nix
      inputs.nixarr.nixosModules.default # media suite, configured in ./services/nixarr.nix
    ]
    ++ (with config.flake.modules.nixos; [
      base
      fish # same wrapped shell as the desktop

      # Everything else is server-only: every file in this folder writes to
      # this name.
      homeserver
    ]);
  };

  flake.modules.nixos.homeserver = {
    system.stateVersion = "25.05";

    # No `nh clean` here; collect garbage on a timer.
    nix.gc = {
      automatic = true;
      dates = "weekly";
      options = "--delete-older-than 14d";
    };
  };
}
