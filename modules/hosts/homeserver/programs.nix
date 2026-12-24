{

  flake.modules.nixos.homeserver = { pkgs, ... }: {
    programs = {
      neovim = {
        enable = true;
        defaultEditor = true;
        viAlias = true;
        vimAlias = true;
      };

      # Terminal multiplexer
      tmux = {
        enable = true;
        clock24 = true;
      };

      git.enable = true;

      # System monitoring
      htop.enable = true;
      # iotop-c: the Python iotop is a script, which the setuid-wrapper
      # integrity check (ensure-wrapper-integrity) rejects as non-ELF.
      iotop = {
        enable = true;
        package = pkgs.iotop-c;
      };
      iftop.enable = true;
      mtr.enable = true; # Network diagnostic tool
    };
  };

}
