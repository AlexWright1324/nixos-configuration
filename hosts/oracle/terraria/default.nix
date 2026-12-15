{ inputs, pkgs, ... }:
{
  /*
    imports = [
      inputs.nix-tmodloader.nixosModules.tmodloader
      inputs.box64-binfmt.nixosModules.default
    ];

    boot.binfmt.emulatedSystems = [
      "i686-linux"
      "x86_64-linux"
      "i386-linux"
      "i486-linux"
      "i586-linux"
      "i686-linux"
    ];
    nix.settings.extra-platforms = [
      "i686-linux"
      "x86_64-linux"
      "i386-linux"
      "i486-linux"
      "i586-linux"
      "i686-linux"
    ];
    box64-binfmt.enable = true;

    services.tmodloader = {
      enable = true;
      steamcmdPackage = pkgs.x86.steamcmd;
      servers = {
        vanilla = {
          enable = true;
          autocreate = "large";
          secure = true;
          noupnp = true;
          install = [
            2928398913
            2819498996
            2565639705
            2619954303
            2563309347
          ];
        };
      };
    };
  */
  services.terraria = {
    enable = true;
    autoCreatedWorldSize = "large";
    messageOfTheDay = "ur a hoe";
    noUPnP = false;
    password = "dave";
    secure = true;
    worldPath = "/var/lib/terraria/world.wld";
    package = pkgs.callPackage ./package.nix { };
    openFirewall = true;

  };
  systemd.services.terraria = {
    serviceConfig = {
      WorkingDirectory = "/var/lib/terraria";
      Restart = "always";
      RestartSec = "5s";
    };
  };
}
