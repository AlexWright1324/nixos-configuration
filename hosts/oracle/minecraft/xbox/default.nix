{ pkgs, ... }:
{
  services.minecraft-servers.servers.xbox = {
    enable = true;

    package = pkgs.velocityServers.velocity.overrideAttrs {
      src = pkgs.fetchurl {
        url = "https://github.com/MCXboxBroadcast/Broadcaster/releases/download/167/MCXboxBroadcastStandalone.jar";
        hash = "sha256-qEr+jY+rhb9df/mucV8n1rEvSeUIa5nBcWYxJ5CIOI0=";
      };
    };

    files = {
      # "config.yml" = ./config.yml;
    };
  };
}
