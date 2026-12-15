{ config, pkgs, ... }:
{
  services.minecraft-servers.servers.lobby = {
    enable = true;

    package =
      (pkgs.velocityServers.velocity.override {
        jre_headless = pkgs.openjdk25_headless;
      }).overrideAttrs
        (oldAttrs: {
          src = pkgs.fetchurl {
            pname = "NanoLimbo";
            url = "https://github.com/Nan1t/NanoLimbo/releases/download/v1.13.0/NanoLimbo.jar";
            version = "1.13.0";
            hash = "sha256-iE3D1JQfsJZN/TSM68Zq+2krFWohPMmA1vR/AkQUMs8=";
          };
        });
  };

  system.activationScripts."lobby-config" = ''
    secret=$(cat "${config.age.secrets.forwardingSecret.path}")
    configFile=${./settings.yml}
    ${pkgs.gnused}/bin/sed "s#@forwardingSecret@#$secret#" "$configFile" > ${config.services.minecraft-servers.dataDir}/lobby/settings.yml
  '';
}
