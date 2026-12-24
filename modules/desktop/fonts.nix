{

  flake.modules.nixos.fonts =
    { pkgs, ... }:
    {
      # Fonts
      fonts.packages = [ pkgs.nerd-fonts.jetbrains-mono ];

      # Set default fonts
      fonts.fontconfig.defaultFonts = {
        monospace = [ "JetBrainsMono Nerd Font" ];
      };
    };

}
