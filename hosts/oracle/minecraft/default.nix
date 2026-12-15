{ inputs, lib, ... }:
{
  imports = [
    inputs.nix-minecraft.nixosModules.minecraft-servers

    ./velocity
    ./lobby
    ./vanilla
    ./xbox
    ./keira-vanilla
    ./modded26
    ./creative

    ./permfixer.nix
  ];

  nixpkgs.overlays = lib.mkForce [ inputs.nix-minecraft.overlay ];

  services.minecraft-servers = {
    enable = true;
    eula = true;
  };

  age.secrets.forwardingSecret = {
    file = ../secrets/forwardingSecret.age;
    owner = "minecraft";
    group = "minecraft";
  };
}
