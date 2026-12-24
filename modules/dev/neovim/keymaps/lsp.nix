let
  inherit (import ./_bind.nix) bind bindLua;
in
{
  flake.modules.neovim.keymaps-lsp = {
    config.vim.keymaps = [
      # ── Diagnostics ───────────────────────────────────────────────────
      (bindLua "n" "<leader>cd" "function() vim.diagnostic.open_float() end" "Line Diagnostics")
      (bindLua "n" "]d" "function() vim.diagnostic.jump({ count=vim.v.count1, float=true }) end"
        "Next Diagnostic"
      )
      (bindLua "n" "[d" "function() vim.diagnostic.jump({ count=-vim.v.count1, float=true }) end"
        "Prev Diagnostic"
      )
      (bindLua "n" "]e"
        "function() vim.diagnostic.jump({ count=vim.v.count1,  severity=vim.diagnostic.severity.ERROR, float=true }) end"
        "Next Error"
      )
      (bindLua "n" "[e"
        "function() vim.diagnostic.jump({ count=-vim.v.count1, severity=vim.diagnostic.severity.ERROR, float=true }) end"
        "Prev Error"
      )
      (bindLua "n" "]w"
        "function() vim.diagnostic.jump({ count=vim.v.count1,  severity=vim.diagnostic.severity.WARN, float=true }) end"
        "Next Warning"
      )
      (bindLua "n" "[w"
        "function() vim.diagnostic.jump({ count=-vim.v.count1, severity=vim.diagnostic.severity.WARN, float=true }) end"
        "Prev Warning"
      )

      # ── LSP ───────────────────────────────────────────────────────────
      (bindLua [
        "n"
        "x"
      ] "<leader>cf" "function() require('conform').format({ force=true }) end" "Format")
      (bindLua [ "n" "x" ] "<leader>cF"
        "function() require('conform').format({ formatters={'injected'}, timeout_ms=3000 }) end"
        "Format Injected Langs"
      )
      (bindLua [ "n" "x" ] "<leader>ca" "function() vim.lsp.buf.code_action() end" "Code Action")
      (bindLua "n" "<leader>cr" "function() vim.lsp.buf.rename() end" "Rename")
      (bind "n" "<leader>cl" "<cmd>checkhealth vim.lsp<cr>" "Lsp Info")
      (bindLua "n" "<leader>co"
        "function() vim.lsp.buf.code_action({ apply=true, context={only={'source.organizeImports'}} }) end"
        "Organize Imports"
      )
      (bindLua [ "n" "x" ] "<leader>cc" "function() vim.lsp.codelens.run() end" "Run Codelens")
      (bindLua "n" "<leader>cC" "function() vim.lsp.codelens.refresh() end" "Refresh Codelens")
      (bindLua "n" "gd" "function() vim.lsp.buf.definition() end" "Goto Definition")
      (bindLua "n" "gD" "function() vim.lsp.buf.declaration() end" "Goto Declaration")
      (
        bindLua "n" "gr" "function() require('fzf-lua').lsp_references() end" "References"
        // {
          nowait = true;
        }
      )
      (bindLua "n" "gI" "function() require('fzf-lua').lsp_implementations() end" "Goto Implementation")
      (bindLua "n" "gy" "function() vim.lsp.buf.type_definition() end" "Goto Type Definition")
      (bindLua "n" "K" "function() vim.lsp.buf.hover() end" "Hover")
      (bindLua "n" "gK" "function() vim.lsp.buf.signature_help() end" "Signature Help")
      (bindLua "i" "<c-k>" "function() vim.lsp.buf.signature_help() end" "Signature Help")

      # ── Quickfix / Location list ──────────────────────────────────────
      (bind "n" "[q" "<cmd>cprev<cr>" "Previous Quickfix")
      (bind "n" "]q" "<cmd>cnext<cr>" "Next Quickfix")
    ];
  };
}
