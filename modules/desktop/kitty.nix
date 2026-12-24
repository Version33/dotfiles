{ inputs, ... }:
{
  perSystem =
    { pkgs, ... }:
    {
      packages.kitty = inputs.wrapper-modules.wrappers.kitty.wrap {
        inherit pkgs;

        font = {
          name = "JetBrainsMono Nerd Font Mono";
          size = 12;
        };
        themeFile = "Catppuccin-Mocha"; # from pkgs.kitty-themes

        keybindings."ctrl+v" = "paste_from_clipboard";

        settings = {
          enable_audio_bell = false;
          cursor_text_color = "background";
          cursor_trail = 3;

          copy_on_select = "clipboard";
          allow_remote_control = "socket-only";
          listen_on = "unix:@mykitty";
          shell_integration = "enabled";

          # In catppuccin/kitty's mocha.conf but missing from kitty-themes' copy.
          scrollbar_handle_color = "#9399b2";
          scrollbar_track_color = "#45475a";
        };
      };
    };

}
