{ config, ... }:
{
  # PipeWire plus the music production setup.
  flake.modules.nixos.audio.imports = with config.flake.modules.nixos; [
    pipewire
    evo-control
    yabridge
    ableton
    septabee
    audio-apps
  ];
}
