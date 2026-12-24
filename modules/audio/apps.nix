{ self, ... }:
{
  flake.modules.nixos.audio-apps =
    { pkgs, ... }:
    {
      environment.systemPackages =
        (with self.packages.${pkgs.stdenv.hostPlatform.system}; [
          bitwig-studio
          ableton-live
        ])
        ++ (with pkgs; [
          lsp-plugins
          renoise # demo build; pass releasePath after purchase for full version
        ]);
    };
}
