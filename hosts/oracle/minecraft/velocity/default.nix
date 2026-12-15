{ config, pkgs, ... }:
{
  services.minecraft-servers.servers.velocity = {
    enable = true;
    enableReload = true;
    openFirewall = true;
    package = pkgs.velocityServers.velocity.override {
      jre_headless = pkgs.openjdk25_headless;
    };

    files = {
      "velocity.toml" = "${
        (pkgs.writeTextFile {
          name = "velocity-config";
          text = builtins.readFile ./velocity.toml;
          destination = "/velocity.toml";
        })
      }/velocity.toml";
    };

    symlinks = {
      "plugins/Geyser-Velocity.jar" =
        let
          version = "latest";
          build = "latest";
        in
        pkgs.fetchurl {
          pname = "Geyser-Velocity";
          version = "${version}-${build}";
          url = "https://download.geysermc.org/v2/projects/geyser/versions/${version}/builds/${build}/downloads/velocity";
          hash = "sha256-feMOqUVk3cgi2dtHfgVxAFiU3vtWfPp2NGTkuq3SPec=";
        };
      "plugins/floodgate-velocity.jar" =
        let
          version = "latest";
          build = "latest";
        in
        pkgs.fetchurl {
          pname = "floodgate-velocity";
          version = "${version}-${build}";
          url = "https://download.geysermc.org/v2/projects/floodgate/versions/${version}/builds/${build}/downloads/velocity";
          hash = "sha256-ZJg1Ai3jf/CSVfxibUv+e8KjuSbQew368fUeEr83AB0=";
        };
      "plugins/ViaVersion.jar" = pkgs.fetchurl {
        pname = "ViaVersion";
        version = "5.13.1+1159";
        url = "https://cdn.modrinth.com/data/P1OZGk5p/versions/e0mLzqqD/ViaVersion-5.13.1-SNAPSHOT.jar?mr_download_reason=standalone";
        hash = "sha256-i+NpwZy3PXvHHj+afP5s5kuEKkg0sgisQ4TU3Iflerk=";
      };
      "forwarding.secret" = config.age.secrets.forwardingSecret.path;
    };
  };

  networking.firewall.allowedUDPPorts = [
    25565
    19132
  ];

  networking.firewall.allowedTCPPorts = [
    # 25565 already enabled
    19132
  ];

  systemd.services.minecraft-server-velocity = {
    environment = {
      LD_LIBRARY_PATH = "${pkgs.lib.makeLibraryPath [ pkgs.openssl ]}";
    };
    serviceConfig.RestrictAddressFamilies = [
      "AF_NETLINK"
    ];
  };

}
