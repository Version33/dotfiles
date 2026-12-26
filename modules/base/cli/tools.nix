{ self, ... }:
{
  flake.modules.nixos.cli-tools =
    { pkgs, ... }:
    {
      environment.systemPackages =
        # Wrapped, configured in this folder and ../shell
        (with self.packages.${pkgs.stdenv.hostPlatform.system}; [
          yazi
          btop
          lazygit
          herdr
          instantcli # `ins`; source is a tag-following tack pin
          atuin
          tealdeer
          superfile
        ])
        ++ (with pkgs; [
          # Files and processes
          p7zip
          ouch
          openvpn
          fzf
          skim
          zoxide
          fd
          ripgrep
          eza
          dust
          duf
          ncdu
          tre-command
          procs
          progress
          lsof
          moreutils
          psmisc # fuser, killall, pstree
          cargo-seek
          macchina
          tokei
        ])
        ++ (with pkgs; [
          # Git tools
          delta
          gh
          bat
          # WORKAROUND(git-ignore-assets): cargo's new build-dir layout moved the generated assets — see WORKAROUNDS.md
          (git-ignore.overrideAttrs {
            postInstall = ''
              assets=$releaseDir/assets
              installManPage $assets/git-ignore.1
              installShellCompletion $assets/git-ignore.{bash,fish} --zsh $assets/_git-ignore
            '';
          })
          gitleaks
          git-secrets
        ])
        ++ (with pkgs; [
          # Hardware tools
          ntfs3g
          efibootmgr
          pciutils
        ])
        ++ (with pkgs; [
          # Network tools
          gping
          rewrk
          sshfs
        ]);
    };
}
