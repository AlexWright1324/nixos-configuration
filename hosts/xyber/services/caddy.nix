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
      plugins = [ "github.com/caddy-dns/cloudflare@v0.2.3" ];
      hash = "sha256-bL1cpMvDogD/pdVxGA8CAMEXazWpFDBiGBxG83SmXLA=";
    };

    virtualHosts = {
      "*.alexjameswright.net".extraConfig = ''
        tls {
          dns cloudflare {env.CLOUDFLARE_API_TOKEN}
        }
      '';
    };

    environmentFile = config.age.secrets.caddyEnvironmentFile.path;
  };

  networking.firewall.allowedTCPPorts = [
    80
    443
  ];
}
