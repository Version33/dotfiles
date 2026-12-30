{
  perSystem =
    { lib, pkgs, ... }:
    {
      # Thumbnailer for STL/3MF/glTF. Software-rendered with cairo, so it works in
      # the GPU-less bwrap sandbox Nautilus runs thumbnailers in. Not in nixpkgs;
      # the alternative there (f3d) costs ~3 GB of closure via VTK and OpenUSD.
      # Bump: change version, then set hash from the build's mismatch error.
      packages."3mfthumb" = pkgs.stdenv.mkDerivation (finalAttrs: {
        pname = "3mfthumb";
        version = "1.2.5";

        src = pkgs.fetchFromGitHub {
          owner = "themanyone";
          repo = "3mfthumb";
          tag = "v${finalAttrs.version}";
          hash = "sha256-ZO4pnFI+d62S1MT8zg7L+j3LKQf7JO1KH+JJR6qjJYc=";
        };

        nativeBuildInputs = [ pkgs.pkg-config ];
        buildInputs = with pkgs; [
          lib3mf
          cairo
          # lib3mf.pc links these
          libzip
          zlib
        ];

        # nixpkgs' lib3mf.pc points at include/lib3mf, not the C++ bindings dir.
        env.NIX_CFLAGS_COMPILE = "-I${lib.getDev pkgs.lib3mf}/include/lib3mf/Bindings/Cpp";

        # Only the CLI: the default goal also probes for the KDE plugin.
        buildFlags = [ "3mfthumb" ];

        # Upstream's install target also handles KDE and refuses non-/usr layouts.
        # Exec must be a store path: the thumbnail sandbox has no system profile
        # on PATH.
        installPhase = ''
          runHook preInstall
          install -Dm755 3mfthumb $out/bin/3mfthumb
          install -Dm444 3mf.thumbnailer $out/share/thumbnailers/3mf.thumbnailer
          substituteInPlace $out/share/thumbnailers/3mf.thumbnailer \
            --replace-fail "TryExec=3mfthumb" "TryExec=$out/bin/3mfthumb" \
            --replace-fail "Exec=3mfthumb" "Exec=$out/bin/3mfthumb"
          runHook postInstall
        '';

        meta = {
          description = "Thumbnailer for 3MF, STL and glTF files";
          homepage = "https://github.com/themanyone/3mfthumb";
          license = lib.licenses.gpl2Only;
          mainProgram = "3mfthumb";
        };
      });
    };
}
