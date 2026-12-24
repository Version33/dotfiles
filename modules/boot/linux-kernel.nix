{

  flake.modules.nixos.linux-kernel =
    { pkgs, ... }:
    {
      # Linux Kernel
      boot = {
        kernel.sysctl."kernel.sysrq" = 1; # Enable all SysRq functions
        kernelPackages = pkgs.linuxPackages_xanmod_latest;
        kernelParams = [
          "quiet"
          # "usbcore.autosuspend=-1"
        ];
      };
    };

}
