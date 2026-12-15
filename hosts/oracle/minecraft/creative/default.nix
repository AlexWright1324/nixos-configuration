{
  pkgs,
  ...
}:
{
  services.minecraft-servers.servers.creative = {
    enable = true;

    package = pkgs.fabricServers.fabric-26_3.override {
      jre_headless = pkgs.openjdk25_headless;
    };

    serverProperties = {
      server-port = 30004;
      max-players = 69;
      motd = "§dAlex's Creative";
      difficulty = "normal";
      gamemode = "creative";
      whitelist = true;
      enforce-secure-profile = false;
      allow-flight = true;
      force-gamemode = true;
      generate-structures = false;
      generator-settings = ''{"biome":"minecraft:plains","layers":[{"block":"minecraft:bedrock","height":1},{"block":"minecraft:stone","height":59},{"block":"minecraft:dirt","height":3},{"block":"minecraft:grass_block","height":1}],"lakes":false,"features":false,"structure_overrides":[]}'';
      level-type = "minecraft:flat";
      enable-command-block = true;
      spawn-protection = 0;
    };
  };
}
