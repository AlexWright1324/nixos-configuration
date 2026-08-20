{ inputs, lib, ... }:
{
  imports = [
    inputs.nix-minecraft.nixosModules.minecraft-servers

    ./velocity
    ./lobby
    # ./xbox
    # ./keira # Disabled until keira wants it :P
    # ./sogcraft
    # ./modded
    ./modded26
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
