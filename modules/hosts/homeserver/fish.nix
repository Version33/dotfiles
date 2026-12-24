{
  flake.modules.nixos.homeserver =
    {
      config,
      lib,
      pkgs,
      ...
    }:
    let
      # Compact greeting: small distro logo, one-line separator, few modules.
      fastfetchConf = pkgs.writeText "fastfetch.jsonc" ''
        {
          "logo": { "type": "small", "padding": { "top": 1 } },
          "display": { "separator": " " },
          "modules": [
            "os",
            "kernel",
            "shell",
            "uptime",
            "memory",
            "break",
            "colors"
          ]
        }
      '';
    in
    {
      programs = {
        fish = {
          enable = true;

          # mkBefore: switch to vi bindings before the atuin/zoxide hooks those
          # modules append (starship's promptInit always runs first).
          interactiveShellInit = lib.mkBefore ''
            # fastfetch greeting (function overrides the default $fish_greeting)
            function fish_greeting
              ${lib.getExe pkgs.fastfetch} --config ${fastfetchConf}
            end
            fish_vi_key_bindings
          '';

          # Defining this option replaces its default (environment.shellAliases),
          # so merge that back in explicitly.
          shellAliases = config.environment.shellAliases // {
            ls = "eza --icons=auto --color=auto --group-directories-first";
            ll = "eza -la --icons=auto --git --header --time-style=relative --group-directories-first";
            la = "eza -a --icons=auto --group-directories-first";
            lt = "eza --tree --icons=auto --level=2";
            g = "git";
            conf = "z ~/.config";
            nsgc = "sudo nix-store --gc";
            ngc = "sudo nix-collect-garbage -d";
            ngc7 = "sudo nix-collect-garbage --delete-older-than 7d";
            ngc14 = "sudo nix-collect-garbage --delete-older-than 14d";
          };
        };

        starship = {
          enable = true;
          settings = lib.importTOML ../../base/shell/starship.toml;
        };

        zoxide.enable = true;

        atuin = {
          enable = true;
          # Ctrl-R only; Up-arrow keeps fish's native history.
          flags = [ "--disable-up-arrow" ];
          daemon.enable = false;
          settings = {
            # No sync account configured — stay local.
            auto_sync = false;
            update_check = false;

            style = "compact";
            inline_height = 20;
            show_preview = true;

            # <Enter> puts the command on the prompt instead of running it.
            enter_accept = false;
          };
        };

        direnv = {
          enable = true;
          nix-direnv.enable = true;
        };
      };

      environment.systemPackages = [
        pkgs.eza
        pkgs.fastfetch
      ];
    };
}
