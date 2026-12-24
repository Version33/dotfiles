{
  # Terminal toys and media converters; not part of `base`.
  flake.modules.nixos.cli-extras =
    { pkgs, ... }:
    {
      environment.systemPackages =
        (with pkgs; [
          # Fun tools
          cmatrix
          pipes-rs
          rsclock
          cava
          figlet
        ])
        ++ (with pkgs; [
          # Media tools
          imagemagick
          ffmpeg-full # superset of `ffmpeg`; also pulled in by the screen recorders
          yt-dlp
          chafa
          viu
          hexyl
          mdcat
          pandoc
          tree-sitter
          gifsicle
        ]);
    };
}
