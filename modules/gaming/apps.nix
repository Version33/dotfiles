{ self, ... }:
{
  flake.modules.nixos.gaming-apps =
    { pkgs, ... }:
    {
      environment.systemPackages = [
        self.packages.${pkgs.stdenv.hostPlatform.system}.osu-lazer-bin # override disables bwrap --die-with-parent so DMS can launch it
        pkgs.prismlauncher
        # WORKAROUND(deadlock-mod-manager-pnpm): nixpkgs pins it to an insecure-marked pnpm — see WORKAROUNDS.md
        (pkgs.deadlock-mod-manager.override { pnpm_11_27_0 = pkgs.pnpm_11; })
      ];
    };
}
