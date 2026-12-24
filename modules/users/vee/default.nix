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
        ];
      };

      # Per-user client config in the system ssh_config; ~/.ssh/config still
      # applies and wins. `originalhost` matches the name typed on the CLI.
      programs.ssh.extraConfig = ''
        Match localuser vee
          AddKeysToAgent yes
        Match localuser vee originalhost homeserver
          HostName 192.168.1.202
          User vee
          IdentityFile ~/.ssh/homeserver
          IdentitiesOnly yes
        Match localuser vee originalhost github.com
          User git
          IdentityFile ~/.ssh/github.com-v33
      '';
    };
}
