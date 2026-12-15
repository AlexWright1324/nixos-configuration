{
  pkgs,
  ...
}:
{
  services.minecraft-servers.servers.vanilla = {
    enable = true;

    package = pkgs.fabricServers.fabric-26_3.override {
      jre_headless = pkgs.openjdk25_headless;
    };

    serverProperties = {
      server-port = 30002;
      max-players = 69;
      motd = "§dAlex's Vanilla";
      difficulty = "normal";
      whitelist = true;
      enforce-secure-profile = false;
      spawn-protection = 0;
    };
  };
}
