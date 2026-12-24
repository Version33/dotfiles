{ inputs, ... }:
{
  imports = [
    inputs.flake-parts.flakeModules.modules
  ];

  # System architectures this flake supports
  systems = [ "x86_64-linux" ];
}
