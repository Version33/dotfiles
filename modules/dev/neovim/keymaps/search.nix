let
  inherit (import ./_bind.nix) bindLua;
in
{
  flake.modules.neovim.keymaps-search = {
    config.vim.keymaps = [
      # ── fzf-lua ───────────────────────────────────────────────────────
      (bindLua "n" "<leader><space>" "function() require('fzf-lua').files() end" "Find Files")
      (bindLua "n" "<leader>ff" "function() require('fzf-lua').files() end" "Find Files")
      (bindLua "n" "<leader>fF" "function() require('fzf-lua').files({ cwd = vim.fn.getcwd() }) end"
        "Find Files (cwd)"
      )
      (bindLua "n" "<leader>fc"
        "function() require('fzf-lua').files({ cwd = vim.fs.normalize('~/nixos/modules/dev/neovim') }) end"
        "Find Config File"
      )
      (bindLua "n" "<leader>fp" "function() Snacks.picker.projects() end" "Projects")
      (bindLua "n" "<leader>fg" "function() require('fzf-lua').git_files() end" "Find Git Files")
      (bindLua "n" "<leader>fr" "function() require('fzf-lua').oldfiles() end" "Recent Files")
      (bindLua "n" "<leader>fR" "function() require('fzf-lua').oldfiles({ cwd = vim.fn.getcwd() }) end"
        "Recent (cwd)"
      )
      (bindLua "n" "<leader>fb" "function() require('fzf-lua').buffers() end" "Buffers")
      (bindLua "n" "<leader>sg" "function() require('fzf-lua').live_grep() end" "Grep")
      (bindLua [ "n" "x" ] "<leader>sw" "function() require('fzf-lua').grep_cword() end" "Grep Word")
      (bindLua "n" "<leader>ss" "function() require('fzf-lua').lsp_document_symbols() end" "LSP Symbols")
      (bindLua "n" "<leader>sS" "function() require('fzf-lua').lsp_workspace_symbols() end"
        "LSP Workspace Symbols"
      )
      (bindLua "n" "<leader>sd" "function() require('fzf-lua').diagnostics_document() end"
        "Document Diagnostics"
      )
      (bindLua "n" "<leader>sD" "function() require('fzf-lua').diagnostics_workspace() end"
        "Workspace Diagnostics"
      )
      (bindLua "n" "<leader>sh" "function() require('fzf-lua').help_tags() end" "Help Pages")
      (bindLua "n" "<leader>sk" "function() require('fzf-lua').keymaps() end" "Keymaps")
      (bindLua "n" "<leader>sc" "function() require('fzf-lua').command_history() end" "Command History")
      (bindLua "n" "<leader>/" "function() require('fzf-lua').lgrep_curbuf() end" "Buffer Lines")

      # ── fzf-lua extended search ───────────────────────────────────────
      (bindLua "n" "<leader>sB" "function() require('fzf-lua').lines() end" "Grep Open Buffers")
      (bindLua "n" "<leader>s\"" "function() require('fzf-lua').registers() end" "Registers")
      (bindLua "n" "<leader>sR" "function() require('fzf-lua').resume() end" "Resume")
      (bindLua "n" "<leader>sj" "function() require('fzf-lua').jumps() end" "Jumps")
      (bindLua "n" "<leader>sm" "function() require('fzf-lua').marks() end" "Marks")
      (bindLua "n" "<leader>sC" "function() require('fzf-lua').commands() end" "Commands")
      (bindLua "n" "<leader>sH" "function() require('fzf-lua').highlights() end" "Highlights")
      (bindLua "n" "<leader>sM" "function() require('fzf-lua').man_pages() end" "Man Pages")
      (bindLua "n" "<leader>sq" "function() require('fzf-lua').quickfix() end" "Quickfix List")
      (bindLua "n" "<leader>su" "function() Snacks.picker.undo() end" "Undo History")
      (bindLua "n" "<leader>s/" "function() require('fzf-lua').search_history() end" "Search History")
      (bindLua "n" "<leader>sp" "function() require('fzf-lua').builtin() end" "Fzf-Lua Builtins")
      (bindLua "n" "<leader>gc" "function() require('fzf-lua').git_commits() end" "Git Commits")
      (bindLua "n" "<leader>gs" "function() require('fzf-lua').git_status() end" "Git Status")

      # ── Grug-far ──────────────────────────────────────────────────────
      (bindLua [ "n" "x" ] "<leader>sr"
        "function() require('grug-far').open({ prefills={ search=vim.fn.expand('<cword>') } }) end"
        "Search and Replace"
      )
    ];
  };
}
