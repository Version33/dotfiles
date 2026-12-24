{ inputs, ... }:
{
  perSystem =
    { pkgs, ... }:
    {
      # The page cache stays in the writable $TEALDEER_CACHE_DIR, so
      # auto_update below can refresh it.
      packages.tealdeer = inputs.wrapper-modules.wrappers.tealdeer.wrap {
        inherit pkgs;
        settings = {
          display = {
            compact = false;
            use_pager = false;
          };
          # Refresh the page cache on staleness instead of manual `tldr -u`.
          updates = {
            auto_update = true;
            auto_update_interval_hours = 720;
          };
        };
      };
    };
}
