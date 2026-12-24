let
  inherit (import ./_bind.nix) bindLua;
in
{
  flake.modules.neovim.keymaps-debug = {
    config.vim.keymaps = [
      # ── nvim-dap (LazyVim) ────────────────────────────────────────────
      (bindLua "n" "<leader>dB"
        "function() require('dap').set_breakpoint(vim.fn.input('Breakpoint condition: ')) end"
        "Breakpoint Condition"
      )
      (bindLua "n" "<leader>db" "function() require('dap').toggle_breakpoint() end" "Toggle Breakpoint")
      (bindLua "n" "<leader>dc" "function() require('dap').continue() end" "Run/Continue")
      (bindLua "n" "<leader>dC" "function() require('dap').run_to_cursor() end" "Run to Cursor")
      (bindLua "n" "<leader>dg" "function() require('dap').goto_() end" "Go to Line (No Execute)")
      (bindLua "n" "<leader>di" "function() require('dap').step_into() end" "Step Into")
      (bindLua "n" "<leader>dj" "function() require('dap').down() end" "Down")
      (bindLua "n" "<leader>dk" "function() require('dap').up() end" "Up")
      (bindLua "n" "<leader>dl" "function() require('dap').run_last() end" "Run Last")
      (bindLua "n" "<leader>do" "function() require('dap').step_out() end" "Step Out")
      (bindLua "n" "<leader>dO" "function() require('dap').step_over() end" "Step Over")
      (bindLua "n" "<leader>dP" "function() require('dap').pause() end" "Pause")
      (bindLua "n" "<leader>dr" "function() require('dap').repl.toggle() end" "Toggle REPL")
      (bindLua "n" "<leader>ds" "function() require('dap').session() end" "Session")
      (bindLua "n" "<leader>dt" "function() require('dap').terminate() end" "Terminate")
      (bindLua "n" "<leader>dw" "function() require('dap.ui.widgets').hover() end" "Widgets")

      # ── nvim-dap-ui (LazyVim) ─────────────────────────────────────────
      (bindLua "n" "<leader>du" "function() require('dapui').toggle({}) end" "Dap UI")
      (bindLua [ "n" "x" ] "<leader>de" "function() require('dapui').eval() end" "Eval")
    ];
  };
}
