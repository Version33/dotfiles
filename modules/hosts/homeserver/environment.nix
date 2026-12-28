{

  flake.modules.nixos.homeserver =
    { pkgs, ... }:
    {
      # System packages
      environment.systemPackages = with pkgs; [
        # Network utilities
        wget

        # Modern CLI tools
        kitty.terminfo # xterm-kitty, for ssh from the desktop
        ripgrep # Fast grep
        fd # Fast find
        bat # Cat with syntax highlighting
        btop # Modern process viewer
        duf # Better df
        dust # Better du
        usbutils

        # File management
        tree
        ncdu # Disk usage analyzer

        # Compression
        unzip
        p7zip

        # Database tools
        sqlite

        # Media
        mpv
        yt-dlp
        ffmpeg

        # AI
        opencode
      ];

      # Shell aliases
      environment.shellAliases = {
        v = "nvim";
      };
    };

}
