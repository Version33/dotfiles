let
  inherit (import ./_bind.nix) bind;
in
{
  flake.modules.neovim.keymaps-windows = {
    config.vim.keymaps = [
      # ── Window navigation ─────────────────────────────────────────────
      (bind "n" "<C-h>" "<C-w>h" "Go to Left Window")
      (bind "n" "<C-j>" "<C-w>j" "Go to Lower Window")
      (bind "n" "<C-k>" "<C-w>k" "Go to Upper Window")
      (bind "n" "<C-l>" "<C-w>l" "Go to Right Window")

      # ── Window resize ─────────────────────────────────────────────────
      (bind "n" "<C-Up>" "<cmd>resize +2<cr>" "Increase Window Height")
      (bind "n" "<C-Down>" "<cmd>resize -2<cr>" "Decrease Window Height")
      (bind "n" "<C-Left>" "<cmd>vertical resize -2<cr>" "Decrease Window Width")
      (bind "n" "<C-Right>" "<cmd>vertical resize +2<cr>" "Increase Window Width")

      # ── Window splits ─────────────────────────────────────────────────
      (bind "n" "<leader>-" "<C-w>s" "Split Window Below")
      (bind "n" "<leader>|" "<C-w>v" "Split Window Right")
      (bind "n" "<leader>wd" "<C-w>c" "Delete Window")

      # ── Tabs ──────────────────────────────────────────────────────────
      (bind "n" "<leader><tab><tab>" "<cmd>tabnew<cr>" "New Tab")
      (bind "n" "<leader><tab>d" "<cmd>tabclose<cr>" "Close Tab")
      (bind "n" "<leader><tab>]" "<cmd>tabnext<cr>" "Next Tab")
      (bind "n" "<leader><tab>[" "<cmd>tabprevious<cr>" "Previous Tab")
      (bind "n" "<leader><tab>f" "<cmd>tabfirst<cr>" "First Tab")
      (bind "n" "<leader><tab>l" "<cmd>tablast<cr>" "Last Tab")
      (bind "n" "<leader><tab>o" "<cmd>tabonly<cr>" "Close Other Tabs")
    ];
  };
}
