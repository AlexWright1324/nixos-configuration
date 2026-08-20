{
  pkgs,
  ...
}:
let
  name = "modded26";
in
{
  services.minecraft-servers.servers.${name} = {
    enable = true;

    package = pkgs.neoforgeServers.neoforge-1_21_1-21_1_248.override {
      jre_headless = pkgs.openjdk25_headless;
    };

    serverProperties = {
      server-port = 30001;
      max-players = 69;
      motd = "modded26";
      enforce-secure-profile = false;
      difficulty = "hard";
    };
  };
}
