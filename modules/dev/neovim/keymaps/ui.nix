let
  inherit (import ./_bind.nix) bindLua;
in
{
  flake.modules.neovim.keymaps-ui = {
    config.vim.keymaps = [
      # ── Which-key meta ────────────────────────────────────────────────
      (bindLua "n" "<leader>?" "function() require('which-key').show({ global=false }) end"
        "Buffer Keymaps (which-key)"
      )
      (bindLua "n" "<c-w><space>" "function() require('which-key').show({ keys='<c-w>', loop=true }) end"
        "Window Hydra Mode (which-key)"
      )

      # ── Noice ─────────────────────────────────────────────────────────
      (bindLua "n" "<leader>snl" "function() require('noice').cmd('last') end" "Noice Last Message")
      (bindLua "n" "<leader>snh" "function() require('noice').cmd('history') end" "Noice History")
      (bindLua "n" "<leader>sna" "function() require('noice').cmd('all') end" "Noice All")
      (bindLua "n" "<leader>snd" "function() require('noice').cmd('dismiss') end"
        "Dismiss All Notifications"
      )
      (bindLua "c" "<S-Enter>" "function() require('noice').redirect(vim.fn.getcmdline()) end"
        "Redirect Cmdline"
      )
      (
        bindLua [ "i" "n" "s" ] "<c-f>"
          "function() if not require('noice.lsp').scroll(4)  then return '<c-f>' end end"
          "Scroll Forward"
        // {
          expr = true;
        }
      )
      (
        bindLua [ "i" "n" "s" ] "<c-b>"
          "function() if not require('noice.lsp').scroll(-4) then return '<c-b>' end end"
          "Scroll Backward"
        // {
          expr = true;
        }
      )

      # ── Notifications ─────────────────────────────────────────────────
      (bindLua "n" "<leader>n" "function() Snacks.notifier.show_history() end" "Notification History")
      (bindLua "n" "<leader>un" "function() Snacks.notifier.hide() end" "Dismiss All Notifications")

      # ── UI inspect ────────────────────────────────────────────────────
      (bindLua "n" "<leader>ui" "function() vim.show_pos() end" "Inspect Pos")
      (bindLua "n" "<leader>uI" "function() vim.treesitter.inspect_tree(); vim.api.nvim_input('I') end"
        "Inspect Tree"
      )

      # ── Snacks Explorer ───────────────────────────────────────────────
      (bindLua "n" "<leader>fe"
        "function() Snacks.explorer({ cwd = Snacks.git.get_root() or vim.fn.getcwd() }) end"
        "Explorer Snacks (root dir)"
      )
      (bindLua "n" "<leader>fE" "function() Snacks.explorer() end" "Explorer Snacks (cwd)")
      (bindLua "n" "<leader>e"
        "function() Snacks.explorer({ cwd = Snacks.git.get_root() or vim.fn.getcwd() }) end"
        "Explorer Snacks (root dir)"
      )
      (bindLua "n" "<leader>E" "function() Snacks.explorer() end" "Explorer Snacks (cwd)")
    ];
  };
}
