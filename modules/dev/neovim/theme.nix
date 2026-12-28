{
  flake.modules.neovim.theme = {
    config.vim.theme = {
      enable = true;
      default = "catppuccin";
      themes.catppuccin = {
        enable = true;
        setupOpts.style = "mocha";
      };
      # The legacy `name` option implied these; only the ones whose plugins
      # this config loads are kept.
      catppuccin.integrations = {
        bufferline.enable = true;
        gitsigns.enable = true;
        noice.enable = true;
        which_key.enable = true;
      };
    };
  };
}
