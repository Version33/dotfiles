{ self, ... }:
{
  flake.modules.nixos.desktop-apps =
    { pkgs, ... }:
    {
      environment.systemPackages =
        # Wrapped, configured in this folder
        (with self.packages.${pkgs.stdenv.hostPlatform.system}; [
          kitty
          goofcord
          proton-drive
          feedback # frozen local snapshot, upstream gone; see WORKAROUNDS.md (feedback-salvaged)
        ])
        ++ (with pkgs; [
          # Applications
          tidal-hifi
          obs-studio
          synthesia
          element-desktop
          proton-pass
          kdePackages.filelight
          qimgv
          imv
          qbittorrent-enhanced
          blender
          gparted
        ])
        ++ (with pkgs; [
          # Wayland / desktop integration
          at-spi2-atk # accessibility bus protocol + daemon
          qt6.qtwayland
          xdg-utils
          playerctl # MPRIS media player control
          grim # screenshot capture
          slurp # region select
          swappy # screenshot annotation
          wl-screenrec # hardware-encoded screen recording
          wl-clipboard
          wl-clip-persist # keep clipboard after the source program exits
          cliphist # clipboard history
          wtype # xdotool type, for wayland
          wlrctl # misc wlroots protocol control
        ])
        ++ (with pkgs; [
          # Spell checking
          nuspell
          hyphen
          hunspell
          hunspellDicts.en_US
        ])
        ++ (with pkgs; [
          # Wine
          wineWow64Packages.staging
          winetricks
          wineWow64Packages.fonts
        ]);
    };
}
