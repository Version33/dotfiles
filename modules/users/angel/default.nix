{ self, ... }:
{
  flake.modules.nixos.users-angel =
    { pkgs, ... }:
    let
      inherit (pkgs.stdenv.hostPlatform) system;
    in
    {
      users.users.angel = {
        isNormalUser = true;
        description = "angel";
        initialHashedPassword = "!";
        shell = self.packages.${system}.fish;
        extraGroups = [
          "input"
          "video"
          "audio"
        ];
        packages = with self.packages.${system}; [
          git-angel
          ssh-angel
        ];
      };
    };
}
