{ inputs, ... }:
{
  # `nix develop` — Nix authoring tools, not installed system-wide.
  perSystem =
    { pkgs, system, ... }:
    {
      devShells.default = pkgs.mkShell {
        packages = with pkgs; [
          nixd # Nix language server
          nixfmt # Nix formatter
          statix # Lints and suggestions for Nix code
          deadnix # Find and remove unused code
          nix-tree # Visualize dependency tree
          nix-output-monitor # Better build output (alias: nom)
          just # Command runner (for justfile)
          inputs.deploy-rs.packages.${system}.default # `deploy .#homeserver`
          inputs.tack.packages.${system}.tack # Input pinning (.tack/); tracks upstream releases
        ];
      };
    };
}
