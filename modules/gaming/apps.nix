{ self, ... }:
{
  flake.modules.nixos.gaming-apps =
    { pkgs, ... }:
    {
      environment.systemPackages = [
        self.packages.${pkgs.stdenv.hostPlatform.system}.osu-lazer-bin # override disables bwrap --die-with-parent so DMS can launch it
        pkgs.prismlauncher
        pkgs.deadlock-mod-manager
      ];
    };
}
