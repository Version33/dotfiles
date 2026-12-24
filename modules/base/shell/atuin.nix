{ inputs, ... }:
{
  perSystem =
    { pkgs, ... }:
    {
      # History stays in the writable XDG data dir; only the config is pinned.
      packages.atuin = inputs.wrapper-modules.wrappers.atuin.wrap {
        inherit pkgs;
        settings = {
          # No sync account configured — stay local.
          auto_sync = false;
          update_check = false;

          # UI
          style = "compact";
          inline_height = 20;
          show_preview = true;

          # <Enter> puts the command on the prompt instead of running it.
          enter_accept = false;
        };
      };
    };
}
