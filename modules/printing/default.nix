{ self, ... }:
{
  # 3D printing: slicer and filament painting.
  flake.modules.nixos.printing =
    { pkgs, ... }:
    {
      environment.systemPackages = with self.packages.${pkgs.stdenv.hostPlatform.system}; [
        orca-slicer # pinned release AppImage; bump version + hash in ./orca-slicer.nix
        hueforge # proprietary; bump via new AppImage + version in ./hueforge.nix
      ];
    };
}
