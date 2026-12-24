{ inputs, ... }:
{
  perSystem =
    { pkgs, ... }:
    {
      # GIT_CONFIG_GLOBAL points at the generated file, replacing ~/.gitconfig
      # and ~/.config/git/config; `git config --global` writes fail (store
      # path) — edit this file instead.
      packages.git-angel = inputs.wrapper-modules.wrappers.git.wrap {
        inherit pkgs;
        settings.user = {
          name = "Angel";
          email = "angel@example.com";
        };
      };
    };
}
