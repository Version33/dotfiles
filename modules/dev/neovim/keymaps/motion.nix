let
  inherit (import ./_bind.nix) bind bindLua;
in
{
  flake.modules.neovim.keymaps-motion = {
    config.vim.keymaps = [
      # ── Better up/down (respect wrapped lines) ────────────────────────
      (bind [ "n" "x" ] "j" "v:count == 0 ? 'gj' : 'j'" "Down" // { expr = true; })
      (bind [ "n" "x" ] "k" "v:count == 0 ? 'gk' : 'k'" "Up" // { expr = true; })
      (bind [ "n" "x" ] "<Down>" "v:count == 0 ? 'gj' : 'j'" "Down" // { expr = true; })
      (bind [ "n" "x" ] "<Up>" "v:count == 0 ? 'gk' : 'k'" "Up" // { expr = true; })

      # ── Saner n/N — always forward/backward, open folds ──────────────
      (bind "n" "n" "'Nn'[v:searchforward].'zv'" "Next Search Result" // { expr = true; })
      (bind [ "x" "o" ] "n" "'Nn'[v:searchforward]" "Next Search Result" // { expr = true; })
      (bind "n" "N" "'nN'[v:searchforward].'zv'" "Prev Search Result" // { expr = true; })
      (bind [ "x" "o" ] "N" "'nN'[v:searchforward]" "Prev Search Result" // { expr = true; })

      # ── Flash treesitter incremental selection ─────────────────────────
      (bindLua [
        "n"
        "x"
      ] "<c-space>" "function() require('flash').treesitter() end" "Flash Treesitter Selection")
    ];
  };
}
