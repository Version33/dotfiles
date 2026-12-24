let
  inherit (import ./_bind.nix) bind;
in
{
  flake.modules.neovim.keymaps-files = {
    config.vim.keymaps = [
      # ── Escape / clear search ─────────────────────────────────────────
      (bind [ "i" "n" "s" ] "<esc>" "<cmd>nohlsearch<cr><esc>" "Escape and Clear hlsearch")
      (bind "n" "<leader>ur" "<cmd>nohlsearch<bar>diffupdate<bar>normal! <C-L><cr>"
        "Redraw / Clear hlsearch / Diff Update"
      )

      # ── Save / quit ───────────────────────────────────────────────────
      (bind [ "i" "x" "n" "s" ] "<C-s>" "<cmd>w<cr><esc>" "Save File")
      (bind "n" "<leader>qq" "<cmd>qa<cr>" "Quit All")
      (bind "n" "<leader>K" "<cmd>norm! K<cr>" "Keywordprg")

      # ── Files ─────────────────────────────────────────────────────────
      (bind "n" "<leader>fn" "<cmd>enew<cr>" "New File")
    ];
  };
}
