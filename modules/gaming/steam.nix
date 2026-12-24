{
  flake.modules.nixos.steam =
    { pkgs, ... }:
    {
      programs = {
        steam = {
          enable = true;

          # WORKAROUND(fhs-diewithparent): launcher helper exit would kill bwrap — see WORKAROUNDS.md
          # niri's spawn double-forks; the intermediate exits immediately so
          # PDEATHSIG kills bwrap before Steam starts. Drop --die-with-parent.
          package = pkgs.steam.override {
            buildFHSEnv = args: pkgs.buildFHSEnv (args // { dieWithParent = false; });
          };
        };

        gamemode = {
          enable = true;
          settings.general.renice = 10;
        };
      };
    };
}
