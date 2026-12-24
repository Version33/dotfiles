{ inputs, ... }:
{
  # `ins pass` decrypts through gpg, which needs an agent with a pinentry.
  # Qt one because the pass menu is also launched from desktop entries, where
  # there is no tty for a curses prompt.
  flake.modules.nixos.instantcli =
    { pkgs, ... }:
    {
      programs.gnupg.agent = {
        enable = true;
        pinentryPackage = pkgs.pinentry-qt;
      };
    };

  perSystem =
    { pkgs, lib, ... }:
    let
      # External tools `ins` subcommands shell out to. Upstream probes for them
      # with `which` and offers to install through pacman/apt/..., none of
      # which exist here, so a missing tool is a dead feature. Names come from
      # the `Dependency` statics in src/**/deps.rs; re-check on big bumps.
      #
      # Left out on purpose: the Arch installer/pacman helpers, X11-only tools
      # (xclip, slop, xrandr, autorandr, xcolor, feh, flameshot), things that
      # are NixOS services rather than binaries (bluez, cups, avahi, cockpit,
      # flatpak, udiskie), user-choice apps the settings TUI merely offers
      # (browsers, themes, kooha, gparted, ...), instantmenu (not in nixpkgs),
      # and the heavy optional ones: umu-launcher (`ins game` Wine prefixes)
      # and chromium (`ins video` slide rendering).
      runtimeDeps = with pkgs; [
        # core
        fzf
        git
        delta
        libnotify
        xdg-utils

        # ins pass
        (pass-wayland.withExtensions (exts: [ exts.pass-otp ]))
        gnupg
        wl-clipboard

        # ins assist
        playerctl
        qrencode
        zbar
        tesseract
        brightnessctl
        grim
        slurp
        wl-mirror
        hyprpicker
        wf-recorder
        imagemagick
        ffmpeg-full # same build the system profile already carries
        mpv
        figlet
        cmatrix
        asciiquarium

        # ins game / ins restic
        restic
        rclone

        # ins resolvething
        fclones

        # ins settings
        cliphist
        fastfetch
        swaybg
        zenity
        wiremix
        bluetui
        smartmontools

        # ins video
        yt-dlp
        pandoc
      ];
    in
    {
      # instantOS `ins` multitool (dotfiles, settings TUI, clipboard, pass
      # frontend, ...). Upstream ships no flake, so the source is a tag-following
      # tack pin and the build lives here.
      packages.instantcli = pkgs.rustPlatform.buildRustPackage {
        pname = "ins";
        inherit ((lib.importTOML (inputs.instantcli + "/Cargo.toml")).package) version;
        src = inputs.instantcli;

        cargoLock = {
          lockFile = inputs.instantcli + "/Cargo.lock";
          # instantOS-libs is a git dependency. Its rev is in Cargo.lock, so
          # this stays pure and needs no hash to re-pin on every tag bump.
          allowBuiltinFetchGit = true;
        };

        nativeBuildInputs = with pkgs; [
          pkg-config
          makeWrapper
          installShellFiles
        ];

        # nixpkgs' cargo hook makes aws-lc-sys (reqwest's rustls backend) and
        # libsqlite3-sys link the system libraries.
        buildInputs = with pkgs; [
          aws-lc
          openssl
          sqlite
        ];

        # The suite mounts NTFS images, runs ffmpeg and shares on-disk state;
        # none of that works in the sandbox.
        doCheck = false;

        postInstall = ''
          install -Dm644 -t $out/share/applications desktop/*.desktop
          install -Dm644 systemd/ins-notify.service $out/lib/systemd/user/ins-notify.service
          substituteInPlace $out/lib/systemd/user/ins-notify.service \
            --replace-fail /usr/bin/ins $out/bin/ins

          installShellCompletion --cmd ins \
            --bash <(COMPLETE=bash $out/bin/ins) \
            --fish <(COMPLETE=fish $out/bin/ins) \
            --zsh <(COMPLETE=zsh $out/bin/ins)

          # Suffixed so anything already on the user's PATH wins.
          wrapProgram $out/bin/ins \
            --suffix PATH : ${lib.makeBinPath runtimeDeps}
        '';

        meta = {
          description = "Swiss Army knife of instantOS utilities";
          homepage = "https://github.com/instantOS/instantCLI";
          license = lib.licenses.gpl2Only;
          mainProgram = "ins";
          platforms = lib.platforms.linux;
        };
      };
    };
}
