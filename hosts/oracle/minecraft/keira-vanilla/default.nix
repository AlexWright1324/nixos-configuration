{
  pkgs,
  ...
}:
{
  services.minecraft-servers.servers.keira-vanilla = {
    enable = true;

    package = pkgs.fabricServers.fabric-26_3.override {
      jre_headless = pkgs.openjdk25_headless;
    };

    serverProperties = {
      server-port = 30003;
      max-players = 69;
      motd = "§dKeira's Vanilla Server";
      difficulty = "hard";
      whitelist = true;
      enforce-secure-profile = false;
    };
  };
}
