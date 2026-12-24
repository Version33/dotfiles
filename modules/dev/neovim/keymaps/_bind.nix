# Keymap constructors shared by every file in this folder.
#
#   bind    mode key action desc   -> one nvf keymap entry (`vim.keymaps` item)
#   bindLua mode key action desc   -> same, with `action` being a Lua expression
#
# `mode` is a mode string ("n") or a list of them ([ "n" "x" ]). Entries are
# silent, which is also nvf's default. Add any other nvf keymap option with
# `//`, e.g. `bind "n" "j" "…" "Down" // { expr = true; }`.
rec {
  bind = mode: key: action: desc: {
    inherit
      mode
      key
      action
      desc
      ;
    silent = true;
  };

  bindLua =
    mode: key: action: desc:
    bind mode key action desc // { lua = true; };
}
