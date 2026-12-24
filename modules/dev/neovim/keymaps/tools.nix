let
  inherit (import ./_bind.nix) bind bindLua;
in
{
  flake.modules.neovim.keymaps-tools =
    { pkgs, lib, ... }:
    let
      omp = lib.getExe pkgs.omp;
    in
    {
      config.vim.keymaps = [
        # ── Trouble ───────────────────────────────────────────────────────
        (bind "n" "<leader>xx" "<cmd>Trouble diagnostics toggle<cr>" "Diagnostics (Trouble)")
        (bind "n" "<leader>xX" "<cmd>Trouble diagnostics toggle filter.buf=0<cr>"
          "Buffer Diagnostics (Trouble)"
        )
        (bind "n" "<leader>cs" "<cmd>Trouble symbols toggle<cr>" "Symbols (Trouble)")
        (bind "n" "<leader>cS" "<cmd>Trouble lsp toggle<cr>" "LSP (Trouble)")
        (bind "n" "<leader>xL" "<cmd>Trouble loclist toggle<cr>" "Location List (Trouble)")
        (bind "n" "<leader>xQ" "<cmd>Trouble qflist toggle<cr>" "Quickfix List (Trouble)")

        # ── Todo-comments ─────────────────────────────────────────────────
        (bindLua "n" "]t" "function() require('todo-comments').jump_next() end" "Next Todo Comment")
        (bindLua "n" "[t" "function() require('todo-comments').jump_prev() end" "Previous Todo Comment")
        (bind "n" "<leader>xt" "<cmd>Trouble todo toggle<cr>" "Todo (Trouble)")
        (bind "n" "<leader>xT" "<cmd>Trouble todo toggle filter={tag={TODO,FIX,FIXME}}<cr>"
          "Todo/Fix/Fixme (Trouble)"
        )
        (bindLua "n" "<leader>st"
          "function() require('fzf-lua').grep({ search='TODO|FIXME|HACK|NOTE', no_esc=true }) end"
          "Todo"
        )

        # ── Session (persistence.nvim) ────────────────────────────────────
        (bindLua "n" "<leader>qs" "function() require('persistence').load() end" "Restore Session")
        (bindLua "n" "<leader>qS" "function() require('persistence').select() end" "Select Session")
        (bindLua "n" "<leader>ql" "function() require('persistence').load({ last=true }) end"
          "Restore Last Session"
        )
        (bindLua "n" "<leader>qd" "function() require('persistence').stop() end"
          "Don't Save Current Session"
        )

        # ── oh-my-pi ──────────────────────────────────────────────────────
        # Ctrl+. needs a terminal that speaks the kitty keyboard protocol
        # (kitty does); otherwise the key never reaches Neovim.
        (bindLua [ "n" "t" ] "<C-.>" ''
          function()
            require("snacks").terminal.toggle("${omp}", {
              win = { position = "right", width = 0.4 },
            })
          end
        '' "oh-my-pi (right split)")

        # ── tuxedo ────────────────────────────────────────────────────────
        (bind "n" "<leader>T" "<cmd>Tuxedo<cr>" "Tuxedo (todo.txt)")
      ];
    };
}
