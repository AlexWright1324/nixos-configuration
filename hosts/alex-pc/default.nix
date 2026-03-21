{
  inputs,
  ...
}:

{
  imports = [
    ./filesystem.nix
    ./hardware.nix
    ./packages.nix
    ./desktop.nix
    ./kernel.nix
    ./users.nix
    ./secrets
    ./home

    ../../modules/common.nix
    ../../modules/locale.nix
    ../../modules/scripts.nix
    ../../modules/fastBoot.nix
    inputs.nixos-hardware.nixosModules.gigabyte-b550

    inputs.nix-index-database.nixosModules.nix-index
  ];

  # DO NOT EDIT
  system.stateVersion = "23.11";
}
