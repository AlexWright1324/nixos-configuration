{
  config,
  pkgs,
  inputs,
  ...
}:
let
  modrinthLib = inputs.nix-modrinth.lib;
  lockfile = modrinthLib.readLockfile ./modrinth.json;
  name = "sogcraft";
in
{
  services.minecraft-servers.servers.${name} = {
    enable = true;

    package = (modrinthLib.getServerPackage pkgs lockfile).override {
      jre_headless = pkgs.jdk25_headless;
    };

    serverProperties = {
      server-port = 30002;
      max-players = 69;
      motd = "sogcraft";
      enforce-secure-profile = false;
      difficulty = "hard";
    };

    symlinks = modrinthLib.symlinksFromLockfile pkgs lockfile;
  };

  system.activationScripts."${name}-proxy" = ''
    secret=$(cat "${config.age.secrets.forwardingSecret.path}")
    configFile=${../FabricProxy-Lite.toml}
    outFile=${config.services.minecraft-servers.dataDir}/${name}/config/FabricProxy-Lite.toml
    touch $outFile
    ${pkgs.gnused}/bin/sed "s#@forwardingSecret@#$secret#" "$configFile" > "$outFile"
  '';

  systemd.services."minecraft-server-${name}" = {
    restartTriggers = [ ../FabricProxy-Lite.toml ];
    path = with pkgs; [
      git
      git-lfs
      openssh
    ];
  };
}
