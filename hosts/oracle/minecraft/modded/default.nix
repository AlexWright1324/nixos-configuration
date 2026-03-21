{
  inputs,
  pkgs,
  ...
}:
let
  inherit (inputs.nix-minecraft.lib) collectFilesAt;
in
{
  services.minecraft-servers.servers.modded = {
    enable = true;

    package = pkgs.neoforgeServers.neoforge-1_21_1-21_1_219;

    serverProperties = {
      server-port = 30003;
      max-players = 69;
      motd = "Modded World";
    };

    jvmOpts = "-Xmx4G -Xms2G";

    symlinks = {
      "mods/neovelocity.jar" = pkgs.fetchurl {
        url = "https://cdn.modrinth.com/data/RT18TcxA/versions/YGKlK28u/neovelocity-1.2.6%2B1.21.1-1.21.5.jar";
        hash = "sha256-m1gW6P1nUmaZe+QejAKJTXlkxi0qp0e8kJnzyp2lvO0=";
      };
    };
  };
}
