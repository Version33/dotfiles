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
        ];
      };

      programs.ssh.extraConfig = ''
        Match localuser angel
          AddKeysToAgent yes
        Match localuser angel originalhost github.com
          User git
          IdentityFile ~/.ssh/github.com-angel
      '';
    };
}
