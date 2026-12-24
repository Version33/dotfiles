{
  flake.modules.nixos.keyboard =
    { pkgs, ... }:
    {
      # NuPhy Air75 HE - WebHID access. Shipped as 70-nuphy.rules rather than
      # extraRules (99-local.rules): uaccess is applied in 73-seat-late.rules,
      # so the tag must be set before that to actually grant the seat ACL.
      services.udev.packages = [
        (pkgs.writeTextFile {
          name = "70-nuphy-rules";
          destination = "/etc/udev/rules.d/70-nuphy.rules";
          text = ''
            KERNEL=="hidraw*", SUBSYSTEM=="hidraw", ATTRS{idVendor}=="19f5", ATTRS{idProduct}=="6120", TAG+="uaccess"
          '';
        })
      ];
    };
}
