{ config, pkgs, ... }:
let
  domain = "auth.alexjameswright.net";
in
{
  services = {
    kanidm = {
      package = pkgs.kanidm_1_9;
      enableServer = true;
      serverSettings = {
        inherit domain;
        origin = "https://${domain}/";
        trust_x_forwarded_for = true;
      };
    };
    caddy.virtualHosts.${domain}.extraConfig = ''
      reverse_proxy ${config.services.kanidm.provision.instanceUrl} {
        header_up Host {host}
        header_up X-Real-IP {http.request.header.CF-Connecting-IP}
      }
    '';
  };
}
