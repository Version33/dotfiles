{
  # Inputs are tack pins (.tack/pins.toml, locked in .tack/pins.lock.json);
  # manage them with `tack`, not `nix flake update`.
  #
  # The exceptions are machine-local files, which tack can't pin; they remain
  # native flake inputs (locked in flake.lock).
  #
  # HueForge: proprietary, paid, account-gated download from
  # shop.thehueforge.com. Not redistributable, so the AppImage stays outside
  # git. Bump by dropping the new AppImage in place, updating this URL, then
  # `nix flake update hueforge-bin`.
  inputs.hueforge-bin = {
    url = "file+file:///home/vee/Proprietary/hueforge/HueForge_Linux_v0.9.4.3.AppImage";
    flake = false;
  };

  # fee[dB]ack: upstream's GitHub repo and nightly release vanished
  # (2026-12-11), so this is the unpacked tree of the last nightly AppImage we
  # had, salvaged from the store. See WORKAROUNDS.md (feedback-salvaged).
  inputs.feedback-bin = {
    url = "tarball+file:///home/vee/Proprietary/feedback/feedback-0.3.0-nightly-extracted.tar.zst";
    flake = false;
  };

  outputs =
    {
      self,
      hueforge-bin,
      feedback-bin,
      ...
    }:
    let
      inputs = import ./.tack // {
        inherit hueforge-bin feedback-bin;
        # WORKAROUND(tack-inputs-prime): see WORKAROUNDS.md
        # flake-parts builds `inputs'` from `self.inputs`, which Nix only fills
        # with native inputs.
        self = self // {
          inherit inputs;
        };
      };
    in
    inputs.flake-parts.lib.mkFlake { inherit inputs; } (inputs.import-tree ./modules);
}
