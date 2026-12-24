let
  inherit (import ./_bind.nix) bind;
in
{
  flake.modules.neovim.keymaps-editing = {
    config.vim.keymaps = [
      # ── Move lines ────────────────────────────────────────────────────
      (bind "n" "<A-j>" "<cmd>execute 'move .+' . v:count1<cr>==" "Move Down")
      (bind "n" "<A-k>" "<cmd>execute 'move .-' . (v:count1 + 1)<cr>==" "Move Up")
      (bind "i" "<A-j>" "<esc><cmd>m .+1<cr>==gi" "Move Down")
      (bind "i" "<A-k>" "<esc><cmd>m .-2<cr>==gi" "Move Up")
      (bind "v" "<A-j>" ":<C-u>execute \"'<,'>move '>+\" . v:count1<cr>gv=gv" "Move Down")
      (bind "v" "<A-k>" ":<C-u>execute \"'<,'>move '<-\" . (v:count1 + 1)<cr>gv=gv" "Move Up")

      # ── Undo break-points in insert mode ──────────────────────────────
      (bind "i" "," ",<c-g>u" null)
      (bind "i" "." ".<c-g>u" null)
      (bind "i" ";" ";<c-g>u" null)

      # ── Better indenting (stay in visual) ─────────────────────────────
      (bind "x" "<" "<gv" "Indent Left")
      (bind "x" ">" ">gv" "Indent Right")

      # ── Comment above / below ─────────────────────────────────────────
      (bind "n" "gco" "o<esc>Vcx<esc><cmd>normal gcc<cr>fxa<bs>" "Add Comment Below")
      (bind "n" "gcO" "O<esc>Vcx<esc><cmd>normal gcc<cr>fxa<bs>" "Add Comment Above")
    ];
  };
}
