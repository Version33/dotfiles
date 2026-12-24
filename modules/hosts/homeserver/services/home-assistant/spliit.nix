{

  flake.modules.nixos.homeserver =
    { config, pkgs, ... }:
    let
      # Household group on the public instance; the sidebar entry opens it.
      groupId = "svvYW2u_Q4ZqWLmE63zqB";
      groupUrl = "https://spliit.app/groups/${groupId}/expenses";

      wwwDir = "${config.services.home-assistant.configDir}/www";

      # Upstream has no tags; version is manifest.json's, src is pinned by rev.
      # Provides the `spliit.create_expense` service only, no UI.
      spliit = pkgs.buildHomeAssistantComponent {
        owner = "franco-giordano";
        domain = "spliit";
        version = "0.3.0";
        src = pkgs.fetchFromGitHub {
          owner = "franco-giordano";
          repo = "ha-spliit";
          rev = "defac6e7be99ea93427c24d04d6928daf597fec8";
          hash = "sha256-VZW7Qpb9ZRuJI85vB9IKRaOWChWUUEwIuZEIS4rhKMc=";
        };
        dependencies = with pkgs.home-assistant.python3Packages; [ requests ];
      };

      # spliit.app cannot be embedded: it forbids framing and sits behind a
      # Vercel bot challenge that a reverse proxy cannot pass. So the panel
      # opens the group in a new tab and leaves a link behind in case the
      # browser blocks the popup.
      panel = pkgs.writeText "spliit-panel.js" ''
        class SpliitPanel extends HTMLElement {
          set panel(panel) {
            if (this._url) return;
            this._url = panel.config.url;
            this.attachShadow({ mode: "open" }).innerHTML = `
              <style>
                :host { display: flex; height: 100%; align-items: center; justify-content: center; }
                a { color: var(--primary-color); font: 1.25rem var(--primary-font-family, sans-serif); }
              </style>
              <a href="''${this._url}" target="_blank" rel="noopener">Open Spliit</a>`;
            window.open(this._url, "_blank", "noopener");
          }
        }
        customElements.define("spliit-panel", SpliitPanel);
      '';
    in
    {
      services.home-assistant = {
        customComponents = [ spliit ];
        config.panel_custom = [
          {
            name = "spliit-panel";
            url_path = "spliit";
            sidebar_title = "Spliit";
            sidebar_icon = "mdi:cash-multiple";
            module_url = "/local/spliit-panel.js";
            config.url = groupUrl;
          }
        ];
      };

      systemd.tmpfiles.rules = [
        "d ${wwwDir} 0755 hass hass -"
        "L+ ${wwwDir}/spliit-panel.js - - - - ${panel}"
      ];
    };

}
