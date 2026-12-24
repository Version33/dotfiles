let
  inherit (import ./_bind.nix) bind bindLua;
in
{
  flake.modules.neovim.keymaps-buffers = {
    config.vim.keymaps = [
      # ── Buffers ───────────────────────────────────────────────────────
      # Note: <S-h>/<S-l> are owned by bufferline (cycleNext/cyclePrevious in ui.nix)
      (bind "n" "[b" "<cmd>bprevious<cr>" "Prev Buffer")
      (bind "n" "]b" "<cmd>bnext<cr>" "Next Buffer")
      (bind "n" "<leader>bb" "<cmd>e #<cr>" "Switch to Other Buffer")
      (bind "n" "<leader>`" "<cmd>e #<cr>" "Switch to Other Buffer")
      (bindLua "n" "<leader>bd" "function() Snacks.bufdelete() end" "Delete Buffer")
      (bindLua "n" "<leader>bo" "function() Snacks.bufdelete.other() end" "Delete Other Buffers")
      (bind "n" "<leader>bD" "<cmd>bd<cr>" "Delete Buffer and Window")

      # ── Bufferline extras ─────────────────────────────────────────────
      (bind "n" "<leader>bp" "<cmd>BufferLineTogglePin<cr>" "Toggle Pin")
      (bind "n" "<leader>bP" "<cmd>BufferLineGroupClose ungrouped<cr>" "Delete Non-Pinned Buffers")
      (bind "n" "<leader>br" "<cmd>BufferLineCloseRight<cr>" "Delete Buffers to the Right")
      (bind "n" "<leader>bl" "<cmd>BufferLineCloseLeft<cr>" "Delete Buffers to the Left")
      (bind "n" "<leader>bj" "<cmd>BufferLinePick<cr>" "Pick Buffer")
      (bind "n" "[B" "<cmd>BufferLineMovePrev<cr>" "Move Buffer Prev")
      (bind "n" "]B" "<cmd>BufferLineMoveNext<cr>" "Move Buffer Next")
    ];
  };
}
