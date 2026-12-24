{
  # Catppuccin Mocha cursor, adw-gtk3 and Papirus icons.
  flake.modules.nixos.theme =
    { pkgs, ... }:
    {
      environment = {
        systemPackages = with pkgs; [
          catppuccin-cursors.mochaDark
          adw-gtk3
          # Papirus-Dark with Catppuccin mocha/mauve folders, matching the DMS
          # theme. DMS's launcher resolves icons itself over $XDG_DATA_DIRS/icons
          # and only sees hicolor without a real theme installed.
          (catppuccin-papirus-folders.override { accent = "mauve"; })
        ];

        sessionVariables = {
          XCURSOR_THEME = "catppuccin-mocha-dark-cursors";
          XCURSOR_SIZE = "24";
          GTK_THEME = "adw-gtk3-dark";
        };

        # GTK only reads settings.ini from $XDG_CONFIG_DIRS (starts at
        # /etc/xdg, not bare /etc), hence etc/xdg here. gtk.css has no
        # system-wide equivalent — only read from per-user $XDG_CONFIG_HOME.
        etc = {
          "xdg/gtk-3.0/settings.ini".text = ''
            [Settings]
            gtk-theme-name=adw-gtk3-dark
            gtk-icon-theme-name=Papirus-Dark
            gtk-application-prefer-dark-theme=1
          '';
          "xdg/gtk-4.0/settings.ini".text = ''
            [Settings]
            gtk-theme-name=adw-gtk3-dark
            gtk-icon-theme-name=Papirus-Dark
            gtk-application-prefer-dark-theme=1
          '';
        };
      };
    };
}
