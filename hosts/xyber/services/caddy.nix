{
  config,
  pkgs,
  ...
}:

{
  services.caddy = {
    enable = true;

    package = pkgs.caddy.withPlugins {
      # https://github.com/caddy-dns/cloudflare
      plugins = [ "github.com/caddy-dns/cloudflare@v0.2.4" ];
      hash = "sha256-J0HWjCPoOoARAxDpG2bS9c0x5Wv4Q23qWZbTjd8nW84=";
    };

    virtualHosts = {
      "*.alexjameswright.net".extraConfig = ''
        tls {
          dns cloudflare {env.CLOUDFLARE_API_TOKEN}
          resolvers 1.1.1.1
        }
      '';
    };
  };

  networking.firewall.allowedTCPPorts = [
    80
    443
  ];

  systemd.services.caddy.serviceConfig.EnvironmentFile = [
    config.age.secrets.caddyEnvironmentFile.path
  ];
}
