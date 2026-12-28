{ inputs, ... }:
{
  perSystem =
    { pkgs, ... }:
    let
      themeFile = pkgs.fetchurl {
        url = "https://raw.githubusercontent.com/catppuccin/lazygit/1a4b26cbc2b5be05cc5494d0d7f764120a2cf86d/themes-mergable/mocha/blue.yml";
        sha256 = "0sci00g3hp8ckvd0nl2my032drphcmkpg4smrs0y411m0dcln9rx";
      };
    in
    {
      packages.lazygit = inputs.wrapper-modules.lib.wrapPackage {
        inherit pkgs;
        # WORKAROUND(lazygit-0.69): nixos-unstable still ships 0.68.0 — see WORKAROUNDS.md
        package = pkgs.lazygit.overrideAttrs (
          finalAttrs: _old: {
            version = "0.69.0";
            src = pkgs.fetchFromGitHub {
              owner = "jesseduffield";
              repo = "lazygit";
              tag = "v${finalAttrs.version}";
              hash = "sha256-/Q3rI0vrPCjG4s8tEGkwrOjGQ/816LqpPdVGRKhTEV8=";
            };
          }
        );
        flags = {
          "--use-config-file" = toString themeFile;
        };
      };
    };

}
