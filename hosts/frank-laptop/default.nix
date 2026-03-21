{ ... }:

{
  imports = [
    ./filesystem.nix
    ./hardware.nix
    ./packages.nix
    ./desktop.nix
    ./users.nix

    ../../modules/common.nix
    ../../modules/locale.nix
    ../../modules/scripts.nix
    ../../modules/fastBoot.nix
  ];

  # DO NOT EDIT
  system.stateVersion = "23.11";
}
