{

  flake.modules.nixos.open-ssh =
    { config, lib, ... }:
    let
      lan = "192.168.1"; # /24
      nft = config.networking.nftables.enable;
    in
    {
      # OpenSSH daemon, reachable from the LAN only.
      services.openssh = {
        enable = true;
        openFirewall = false;
        settings = {
          PasswordAuthentication = false;
          KbdInteractiveAuthentication = false;
          PermitRootLogin = "no";
          AllowUsers = [ "vee@${lan}.*" ];
        };
      };

      # Accept port 22 only from the local subnet. NixOS has no
      # backend-neutral source-filtered rule, so write it for whichever
      # firewall backend the host uses.
      networking.firewall = {
        extraCommands = lib.mkIf (!nft) ''
          iptables -A nixos-fw -p tcp --dport 22 -s ${lan}.0/24 -j nixos-fw-accept
        '';
        extraInputRules = lib.mkIf nft ''
          ip saddr ${lan}.0/24 tcp dport 22 accept
        '';
      };
    };

}
