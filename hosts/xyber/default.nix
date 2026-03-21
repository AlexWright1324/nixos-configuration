{
  ...
}:
{
  imports = [
    ../../modules/common.nix
    ../../modules/locale.nix
    ./virtualization.nix
    ./networking.nix
    ./hardware.nix
    ./disko.nix
    ./users.nix
    ./services
    ./secrets
  ];

  systemd.enableEmergencyMode = false;

  # DO NOT EDIT
  system.stateVersion = "25.05";
}

# nixos-rebuild switch --target-host root@192.168.1.2 --flake .#xyber
