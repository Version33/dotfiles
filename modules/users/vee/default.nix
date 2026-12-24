{ self, ... }:
{
  flake.modules.nixos.users-vee =
    { pkgs, ... }:
    let
      inherit (pkgs.stdenv.hostPlatform) system;
    in
    {
      users.users.vee = {
        isNormalUser = true;
        description = "vee";
        initialHashedPassword = "!";
        openssh.authorizedKeys.keyFiles = [
          ./keys/phone.pub
          ./keys/ipad.pub
        ];
        shell = self.packages.${system}.fish;
        extraGroups = [
          "input"
          "wheel"
          "video"
          "audio"
          "dialout"
        ];
        packages = with self.packages.${system}; [
          git-vee
          ssh-vee
        ];
      };
    };
}
