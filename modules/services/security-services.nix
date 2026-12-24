{

  flake.modules.nixos.security-services =
    { pkgs, ... }:
    {

      security = {
        sudo-rs = {
          enable = true;
          execWheelOnly = true;
        };
        sudo.enable = false;
      };

      users.users.root.hashedPassword = "!";

      services.fail2ban.enable = true;

      environment.systemPackages = with pkgs; [
        vulnix # scan command: vulnix --system
      ];

    };

}
