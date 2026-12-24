{
  flake.modules.nixos.k0or =
    { pkgs, lib, ... }:
    let
      ethtool = lib.getExe pkgs.ethtool;
      nic = "enp10s0";
    in
    {
      # WORKAROUND(rtl8126-forced-slave): link corrupts frames whenever the NIC resolves as clock master — see WORKAROUNDS.md
      systemd.services.rtl8126-forced-slave = {
        description = "Force the RTL8126 to clock slave";
        wantedBy = [ "multi-user.target" ];
        bindsTo = [ "sys-subsystem-net-devices-${nic}.device" ];
        after = [ "sys-subsystem-net-devices-${nic}.device" ];
        serviceConfig = {
          Type = "oneshot";
          RemainAfterExit = true;
          ExecStart = pkgs.writeShellScript "rtl8126-forced-slave" ''
            # The kernel accepts but skips a request for the value the PHY
            # register already reads, and that register outlives a reboot.
            # phylib then never learns the setting and does not restore it
            # when S3 resets the PHY. Leave forced-slave first so the set
            # that follows is a real change. No cfg is reported until
            # networkd has brought the link up and the PHY was polled once.
            for _ in $(${pkgs.coreutils}/bin/seq 60); do
              case "$(${ethtool} ${nic} 2>/dev/null | ${pkgs.gnused}/bin/sed -n 's/.*master-slave cfg: //p')" in
                "") ;;
                "forced slave") ${ethtool} -s ${nic} master-slave preferred-slave ;;
                *) ${ethtool} -s ${nic} master-slave forced-slave && exit 0 ;;
              esac
              ${pkgs.coreutils}/bin/sleep 0.5
            done
            exit 1
          '';
        };
      };
    };
}
